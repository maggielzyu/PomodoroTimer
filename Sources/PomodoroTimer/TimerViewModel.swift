import Foundation
import AppKit
import Combine

@MainActor
final class TimerViewModel: ObservableObject {
    enum SessionType {
        case work, rest

        var duration: Int {
            switch self {
            case .work: return 25 * 60
            case .rest: return 5 * 60
            }
        }
    }

    @Published var timeRemaining: Int = SessionType.work.duration
    @Published var isRunning = false
    @Published var sessionType: SessionType = .work

    var progress: Double {
        1.0 - Double(timeRemaining) / Double(sessionType.duration)
    }

    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var statusText: String {
        sessionType == .work ? "专注中" : "休息中"
    }

    private var timerCancellable: AnyCancellable?

    func start() {
        guard !isRunning else { return }
        isRunning = true
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        isRunning = false
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    func reset() {
        pause()
        sessionType = .work
        timeRemaining = sessionType.duration
    }

    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            switchSession()
        }
    }

    private func switchSession() {
        pause()
        playSound()
        sessionType = sessionType == .work ? .rest : .work
        timeRemaining = sessionType.duration
    }

    private func playSound() {
        NSSound(named: "Purr")?.play()
    }
}
