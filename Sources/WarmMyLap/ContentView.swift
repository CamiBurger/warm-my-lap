import SwiftUI

struct ContentView: View {
    @ObservedObject private var warmer = ThreadWarmer.shared
    private let maxThreads = ProcessInfo.processInfo.activeProcessorCount
    @State private var threadCount: Int

    init() {
        _threadCount = State(initialValue: ProcessInfo.processInfo.activeProcessorCount)
    }

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Picker("", selection: $threadCount) {
                    ForEach(1...maxThreads, id: \.self) { count in
                        Text(count == maxThreads ? "\(count) 🔥" : "\(count)").tag(count)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 80)
                .disabled(warmer.isWarming)
            }

            Spacer()

            Button(action: toggle) {
                Text(warmer.isWarming ? "Cool Down" : "Warm My Lap")
                    .font(.title2.bold())
                    .frame(width: 200, height: 60)
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
        .frame(width: 320, height: 220)
    }

    private func toggle() {
        if warmer.isWarming {
            warmer.stop()
        } else {
            warmer.start(threadCount: threadCount)
        }
    }
}
