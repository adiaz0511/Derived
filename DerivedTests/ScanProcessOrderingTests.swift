import Foundation
import Testing
@testable import Derived

@MainActor
struct ScanProcessOrderingTests {
    @Test(arguments: [false, true])
    func checksProcessesAfterSimulatorDiscovery(externalSimctl: Bool) async throws {
        let home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(
            at: home.appending(path: "Library/Developer/XCTestDevices"),
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: home) }

        let runner = DiscoveryRunner(externalSimctl: externalSimctl)
        let model = AppModel(
            fileSystemScanner: FileSystemScanner(homeDirectory: home),
            simulatorScanner: CoreSimulatorScanner(runner: runner),
            xctestScanner: XCTestScanner(runner: runner, homeDirectory: home),
            processMonitor: ProcessMonitor(runner: runner)
        )
        await model.scan()
        let expected = externalSimctl ? ["simctl"] : []
        #expect(model.report?.activeProcesses == expected)

        let agentRunner = DiscoveryRunner(externalSimctl: externalSimctl)
        let engine = LiveAgentCleanupEngine(
            fileSystemScanner: FileSystemScanner(homeDirectory: home),
            simulatorScanner: CoreSimulatorScanner(runner: agentRunner),
            xctestScanner: XCTestScanner(runner: agentRunner, homeDirectory: home),
            processMonitor: ProcessMonitor(runner: agentRunner)
        )
        let scan = await engine.scan()
        #expect(scan.activeProcesses == expected)
    }
}

private actor DiscoveryRunner: CommandRunning {
    private let externalSimctl: Bool
    private var completed: Set<[String]> = []

    init(externalSimctl: Bool) {
        self.externalSimctl = externalSimctl
    }

    func run(executable: String, arguments: [String]) async throws -> CommandResult {
        let output: String
        if executable == "/bin/ps" {
            #expect(completed.count == 3)
            output = externalSimctl || completed.count < 3 ? "/usr/bin/simctl" : ""
        } else {
            #expect(arguments.first == "simctl")
            completed.insert(arguments)
            output = arguments.contains("runtime") ? "{}" : #"{"devices":{},"runtimes":[]}"#
        }
        return CommandResult(executable: executable, arguments: arguments, standardOutput: output,
                             standardError: "", exitCode: 0)
    }
}
