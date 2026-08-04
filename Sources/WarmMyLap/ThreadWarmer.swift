import Foundation
import Combine

final class ThreadWarmer: ObservableObject {
    static let shared = ThreadWarmer()

    @Published private(set) var isWarming = false
    private var processes: [Process] = []

    private init() {}

    func start(threadCount: Int) {
        guard !isWarming else { return }
        for _ in 0..<threadCount {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/yes")
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            if let _ = try? process.run() {
                processes.append(process)
            }
        }
        isWarming = true
    }

    func stop() {
        for process in processes where process.isRunning {
            process.terminate()
        }
        processes.removeAll()
        isWarming = false
    }
}
