import Darwin
import dnssd
import Foundation
import Synchronization

private final class DNSSDProbeContext: @unchecked Sendable {
    private let continuationLock: Mutex<CheckedContinuation<DNSProbeResult, Never>?>
    private let targetID: UUID
    private let startedAt: Date
    private let startedReference: CFAbsoluteTime
    private let queue: DispatchQueue

    // Accessed exclusively on `queue`.
    private var serviceRef: DNSServiceRef?
    private var timeoutTimer: DispatchSourceTimer?
    private var noRecordsGraceTimer: DispatchSourceTimer?
    private var retainedSelf: Unmanaged<DNSSDProbeContext>?
    private var probeTimeout: TimeInterval = 2.5
    private var resolvedAddresses = 0
    private var noSuchRecordCount = 0
    private var didFinishOnQueue = false

    init(
        targetID: UUID,
        startedAt: Date,
        startedReference: CFAbsoluteTime,
        queue: DispatchQueue,
        continuation: CheckedContinuation<DNSProbeResult, Never>)
    {
        continuationLock = Mutex(continuation)
        self.targetID = targetID
        self.startedAt = startedAt
        self.startedReference = startedReference
        self.queue = queue
    }

    func start(host: String, timeout: TimeInterval) {
        queue.async {
            self.startOnQueue(host: host, timeout: timeout)
        }
    }

    func cancel() {
        resumeIfPending(success: false, resolvedAddresses: 0, failure: .cancelled)
        queue.async {
            self.cleanupOnQueue()
        }
    }

    private func startOnQueue(host: String, timeout: TimeInterval) {
        guard !didFinishOnQueue, hasPendingContinuation else { return }
        probeTimeout = timeout

        let unmanaged = Unmanaged.passRetained(self)
        var createdRef: DNSServiceRef?
        let createStatus = host.withCString { hostCString in
            DNSServiceGetAddrInfo(
                &createdRef,
                0,
                0,
                DNSServiceProtocol(0),
                hostCString,
                Self.addrInfoCallback,
                unmanaged.toOpaque())
        }

        guard createStatus == kDNSServiceErr_NoError, let createdRef else {
            unmanaged.release()
            finishOnQueue(success: false, resolvedAddresses: 0, failure: Self.failure(for: createStatus))
            return
        }

        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + timeout)
        timer.setEventHandler { [weak self] in
            self?.finishOnQueue(
                success: false,
                resolvedAddresses: 0,
                failure: .timeout,
                overrideDurationMs: max(0, timeout * 1000))
        }
        timer.resume()

        serviceRef = createdRef
        timeoutTimer = timer
        retainedSelf = unmanaged

        let queueStatus = DNSServiceSetDispatchQueue(createdRef, queue)
        guard queueStatus == kDNSServiceErr_NoError else {
            finishOnQueue(success: false, resolvedAddresses: 0, failure: Self.failure(for: queueStatus))
            return
        }
    }

    private func handleCallbackOnQueue(flags: DNSServiceFlags, errorCode: DNSServiceErrorType, hasAddress: Bool) {
        guard !didFinishOnQueue else { return }
        let moreComing = (flags & DNSServiceFlags(kDNSServiceFlagsMoreComing)) != 0

        if errorCode != kDNSServiceErr_NoError {
            if resolvedAddresses > 0 {
                finishOnQueue(success: true, resolvedAddresses: resolvedAddresses, failure: nil)
                return
            }

            if Int(errorCode) == Int(kDNSServiceErr_NoSuchRecord) {
                noSuchRecordCount += 1
                if moreComing {
                    return
                }
                if noSuchRecordCount >= 2 {
                    finishOnQueue(success: false, resolvedAddresses: 0, failure: .noRecords)
                    return
                }
                // On dual-stack systems, AAAA NoSuchRecord can arrive before A; allow a brief grace window.
                scheduleNoRecordsGraceTimer()
                return
            }

            finishOnQueue(success: false, resolvedAddresses: 0, failure: Self.failure(for: errorCode))
            return
        }

        if hasAddress, (flags & DNSServiceFlags(kDNSServiceFlagsAdd)) != 0 {
            resolvedAddresses += 1
            noRecordsGraceTimer?.cancel()
            noRecordsGraceTimer = nil
        }

        if !moreComing {
            if resolvedAddresses > 0 {
                finishOnQueue(success: true, resolvedAddresses: resolvedAddresses, failure: nil)
            } else {
                finishOnQueue(success: false, resolvedAddresses: 0, failure: .noRecords)
            }
        }
    }

    private func scheduleNoRecordsGraceTimer() {
        guard noRecordsGraceTimer == nil else { return }
        let graceSeconds = max(0.05, min(probeTimeout, 0.75))
        let graceTimer = DispatchSource.makeTimerSource(queue: queue)
        graceTimer.schedule(deadline: .now() + graceSeconds)
        graceTimer.setEventHandler { [weak self] in
            guard let self, !didFinishOnQueue else { return }
            if resolvedAddresses > 0 {
                finishOnQueue(success: true, resolvedAddresses: resolvedAddresses, failure: nil)
            } else {
                finishOnQueue(success: false, resolvedAddresses: 0, failure: .noRecords)
            }
        }
        noRecordsGraceTimer = graceTimer
        graceTimer.resume()
    }

    private func finishOnQueue(
        success: Bool,
        resolvedAddresses: Int,
        failure: DNSFailure?,
        overrideDurationMs: Double? = nil)
    {
        guard !didFinishOnQueue else { return }
        resumeIfPending(
            success: success,
            resolvedAddresses: resolvedAddresses,
            failure: failure,
            overrideDurationMs: overrideDurationMs)
        cleanupOnQueue()
    }

    private func cleanupOnQueue() {
        guard !didFinishOnQueue else { return }
        didFinishOnQueue = true
        timeoutTimer?.cancel()
        timeoutTimer = nil
        noRecordsGraceTimer?.cancel()
        noRecordsGraceTimer = nil
        if let serviceRef {
            self.serviceRef = nil
            DNSServiceRefDeallocate(serviceRef)
        }
        if let retainedSelf {
            self.retainedSelf = nil
            retainedSelf.release()
        }
    }

    private var hasPendingContinuation: Bool {
        continuationLock.withLock { $0 != nil }
    }

    private func resumeIfPending(
        success: Bool,
        resolvedAddresses: Int,
        failure: DNSFailure?,
        overrideDurationMs: Double? = nil)
    {
        let continuation = continuationLock.withLock { value -> CheckedContinuation<DNSProbeResult, Never>? in
            defer { value = nil }
            return value
        }
        guard let continuation else { return }

        let durationMs = overrideDurationMs ?? max(0, (CFAbsoluteTimeGetCurrent() - startedReference) * 1000)
        let result = DNSProbeResult(
            targetID: targetID,
            startedAt: startedAt,
            durationMs: durationMs,
            success: success,
            resolvedAddresses: resolvedAddresses,
            failure: failure)
        continuation.resume(returning: result)
    }

    private static let addrInfoCallback: DNSServiceGetAddrInfoReply =
        { _, flags, _, errorCode, _, address, _, context in
            guard let context else { return }
            let probe = Unmanaged<DNSSDProbeContext>.fromOpaque(context).takeUnretainedValue()
            probe.handleCallbackOnQueue(flags: flags, errorCode: errorCode, hasAddress: address != nil)
        }

    private static func failure(for status: DNSServiceErrorType) -> DNSFailure {
        switch Int(status) {
        case Int(kDNSServiceErr_NoSuchRecord), Int(kDNSServiceErr_NoSuchName):
            .noRecords
        case Int(kDNSServiceErr_Timeout):
            .timeout
        case Int(kDNSServiceErr_ServiceNotRunning), Int(kDNSServiceErr_Unknown), Int(kDNSServiceErr_BadParam):
            .resolverFailure
        default:
            .unknown
        }
    }
}

public struct DNSProbeRunner: DNSProbing {
    private let queue: DispatchQueue

    public init(queue: DispatchQueue? = nil) {
        if let queue {
            self.queue = DispatchQueue(label: "dev.signalbar.dns-probe", target: queue)
        } else {
            self.queue = DispatchQueue(label: "dev.signalbar.dns-probe")
        }
    }

    public func probe(target: ProbeTarget) async -> DNSProbeResult {
        let startedAt = Date()
        if Self.isLiteralIPAddress(target.host) {
            return DNSProbeResult(
                targetID: target.id,
                startedAt: startedAt,
                durationMs: 0,
                success: true,
                resolvedAddresses: 1,
                failure: nil)
        }

        let startedReference = CFAbsoluteTimeGetCurrent()
        let contextBox = Mutex<DNSSDProbeContext?>(nil)

        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                let context = DNSSDProbeContext(
                    targetID: target.id,
                    startedAt: startedAt,
                    startedReference: startedReference,
                    queue: queue,
                    continuation: continuation)
                contextBox.withLock { $0 = context }
                if Task.isCancelled {
                    context.cancel()
                } else {
                    context.start(host: target.host, timeout: target.timeout)
                }
            }
        } onCancel: {
            let context = contextBox.withLock { $0 }
            context?.cancel()
        }
    }

    private static func isLiteralIPAddress(_ host: String) -> Bool {
        var ipv4 = in_addr()
        if host.withCString({ inet_pton(AF_INET, $0, &ipv4) }) == 1 {
            return true
        }
        var ipv6 = in6_addr()
        return host.withCString { inet_pton(AF_INET6, $0, &ipv6) } == 1
    }
}
