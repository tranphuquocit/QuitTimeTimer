import SwiftUI
import AppKit

@main
struct QuitTimeTimerApp: App {
    @NSApplicationDelegateAdaptor(DailyReportReminder.self) private var dailyReportReminder
    @State private var timeRemaining: String = "--:--:--"
    @State private var timer: Timer? = nil
    @State private var isRunning: Bool = false
    @State private var hasStarted: Bool = false

    @State private var schedule: WorkSchedule?

    init() {
        // Chỉ hiển thị trên menu bar, không chiếm chỗ trên Dock
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        MenuBarExtra {
            TimelineView(.everyMinute) { context in
                WorkTimerPanel(date: context.date, timeRemaining: timeRemaining,
                               isRunning: isRunning, schedule: schedule) {
                    if isRunning {
                        stopTimer()
                    } else {
                        startCountdown()
                    }
                } quit: {
                    NSApplication.shared.terminate(nil)
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "timer")
                Text("\(isRunning ? (schedule?.phase ?? "Đang cập nhật") : "Đang dừng") • \(timeRemaining)")
            }
            .onAppear {
                // Tự bắt đầu một lần khi ứng dụng mở.
                guard !hasStarted else { return }
                hasStarted = true
                startCountdown()
            }
        }
        .menuBarExtraStyle(.window)
    }

    func startCountdown() {
        stopTimer()
        schedule = nil
        isRunning = true
        updateTime()

        let newTimer = Timer(timeInterval: 1.0, repeats: true) { _ in
            updateTime()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    func updateTime() {
        let now = Date()
        // Chỉ báo khi đi qua mốc kết thúc buổi, không báo lúc vừa mở app.
        if let previous = schedule, now >= previous.target,
           let message = previous.completionMessage {
            NSSound(named: "Glass")?.play()
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/say")
            process.arguments = [message]
            try? process.run()
        }

        let current = WorkSchedule.at(now)
        schedule = current
        let seconds = max(0, Int(ceil(current.target.timeIntervalSince(now))))
        timeRemaining = String(format: "%02d:%02d:%02d",
                               seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }
}
