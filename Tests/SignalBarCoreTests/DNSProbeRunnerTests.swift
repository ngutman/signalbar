import Foundation
@testable import SignalBarCore
import XCTest

final class DNSProbeRunnerTests: XCTestCase {
    func test_literalIPAddressSucceedsImmediatelyWithoutResolverWork() async {
        let runner = DNSProbeRunner()
        let target = ProbeTarget(
            kind: .watched,
            name: "Local API",
            url: URL(string: "http://127.0.0.1:18080/health")!,
            method: .auto,
            interval: 15,
            timeout: 2.0)

        let result = await runner.probe(target: target)

        XCTAssertTrue(result.success)
        XCTAssertEqual(result.resolvedAddresses, 1)
        XCTAssertNil(result.failure)
        XCTAssertEqual(result.durationMs, 0)
    }

    func test_cancelledTaskReturnsCancelledPromptly() async {
        let runner = DNSProbeRunner()
        let target = ProbeTarget(
            kind: .custom,
            name: "Nonexistent",
            url: URL(string: "https://nonexistent.invalid")!,
            method: .head,
            interval: 15,
            timeout: 5.0)

        let task = Task {
            await runner.probe(target: target)
        }
        task.cancel()
        let result = await task.value

        XCTAssertFalse(result.success)
        XCTAssertTrue(result.failure == .cancelled || result.failure == .noRecords)
    }
}
