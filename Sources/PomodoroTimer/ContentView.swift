import SwiftUI

struct ContentView: View {
    @StateObject private var vm = TimerViewModel()

    private var ringColor: Color {
        vm.sessionType == .work
            ? Color(red: 0.91, green: 0.30, blue: 0.24)
            : Color(red: 0.18, green: 0.80, blue: 0.44)
    }

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            ZStack {
                // Background ring
                Circle()
                    .stroke(ringColor.opacity(0.2), lineWidth: 12)
                    .frame(width: 200, height: 200)

                // Progress ring
                Circle()
                    .trim(from: 0, to: vm.progress)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: vm.progress)

                // Time display
                VStack(spacing: 4) {
                    Text(vm.timeString)
                        .font(.system(size: 48, weight: .light, design: .monospaced))
                        .foregroundColor(.primary)

                    Text(vm.statusText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }

            // Control buttons
            HStack(spacing: 20) {
                if vm.isRunning {
                    ControlButton(title: "暂停", icon: "pause.fill", color: .orange) {
                        vm.pause()
                    }
                } else {
                    ControlButton(title: "开始", icon: "play.fill", color: ringColor) {
                        vm.start()
                    }
                }

                ControlButton(title: "重置", icon: "arrow.counterclockwise", color: .gray) {
                    vm.reset()
                }
            }

            Spacer()
        }
        .frame(width: 320, height: 420)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

struct ControlButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(title)
                    .font(.system(size: 12))
            }
            .foregroundColor(.white)
            .frame(width: 72, height: 60)
            .background(color)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}
