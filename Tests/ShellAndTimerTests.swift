import XCTest

final class ShellAndTimerTests: XCTestCase {
    func testShellDataDoesNotDeadlockOnLargeStderr() {
        let expectation = expectation(description: "shellData finishes without stderr deadlock")
        var output: Data?

        DispatchQueue.global(qos: .userInitiated).async {
            output = shellData(["python3 -c 'import sys; sys.stderr.write(\"e\" * 120000); sys.stdout.write(\"ok\")'"])
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 5.0)
        XCTAssertEqual(output.flatMap { String(data: $0, encoding: .utf8) }, "ok")
    }

    func testShellDataReturnsNilOnNonZeroExit() {
        XCTAssertNil(shellData(["exit 42"]))
    }

    func testShellPipeStreamsOutputAndTerminatesCleanlyOnEOF() {
        let terminated = expectation(description: "shellPipe terminates")
        let receivedLock = NSLock()
        var received = ""

        shellPipe(
            "printf 'line1\\nline2\\n'",
            onData: { chunk in
                receivedLock.lock()
                received += chunk
                receivedLock.unlock()
            },
            didTerminate: {
                terminated.fulfill()
            }
        )

        wait(for: [terminated], timeout: 5.0)
        receivedLock.lock()
        let captured = received
        receivedLock.unlock()
        XCTAssertTrue(captured.contains("line1"))
        XCTAssertTrue(captured.contains("line2"))
    }
}
