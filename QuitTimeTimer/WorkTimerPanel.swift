import SwiftUI

struct WorkTimerPanel: View {
    let date: Date
    let timeRemaining: String
    let isRunning: Bool
    let schedule: WorkSchedule?
    let toggleCountdown: () -> Void
    let quit: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let theme = WeekdayTheme(date: date)
        let accent = colorScheme == .dark ? theme.darkAccent : theme.lightAccent

        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(.dauDoLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Đậu Đỏ")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accent)
                    Text("Đồng hồ giờ làm")
                        .font(.headline)
                }
                Spacer(minLength: 4)
                Text(theme.dayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(accent.opacity(0.10), in: Capsule())
            }

            VStack(alignment: .leading, spacing: 5) {
                Label {
                    Text(isRunning ? (schedule?.phase ?? "Đang cập nhật") : "Đang dừng")
                        .font(.subheadline.weight(.semibold))
                } icon: {
                    Image(systemName: isRunning ? "circle.fill" : "pause.circle")
                        .font(.caption2)
                        .foregroundStyle(isRunning ? accent : .secondary)
                }
                Text("Thứ Hai–Thứ Sáu • 08:00–12:00 / 13:00–17:00")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 6) {
                Text(schedule?.caption ?? "Thời gian còn lại")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                Text(timeRemaining)
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(accent)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
            .background(accent.opacity(theme.isWeekend ? 0.065 : 0.11),
                        in: RoundedRectangle(cornerRadius: 14))

            HStack {
                Button("Thoát ứng dụng", action: quit)
                    .keyboardShortcut("q")
                Spacer()
                Button(isRunning ? "Tắt đếm" : "Bắt đầu theo lịch", action: toggleCountdown)
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                    .foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
            }
        }
        .padding(16)
        .frame(width: 320)
        .background(alignment: .top) {
            accent.opacity(theme.isWeekend ? 0.035 : 0.07)
        }
    }
}

private struct WeekdayTheme {
    let dayName: String
    let lightAccent: Color
    let darkAccent: Color
    var isWeekend = false

    init(date: Date, calendar: Calendar = .current) {
        switch calendar.component(.weekday, from: date) {
        case 2:
            self.init("Thứ Hai", light: 0xAA343F, dark: 0xFF9DA3)
        case 3:
            self.init("Thứ Ba", light: 0x0B7564, dark: 0x80DAC7)
        case 4:
            self.init("Thứ Tư", light: 0x2A5EAD, dark: 0x97BEFF)
        case 5:
            self.init("Thứ Năm", light: 0x7345AA, dark: 0xCDB0FF)
        case 6:
            self.init("Thứ Sáu", light: 0x98510C, dark: 0xFFBC78)
        case 7:
            self.init("Thứ Bảy", light: 0x776078, dark: 0xD6BED7, isWeekend: true)
        default:
            self.init("Chủ Nhật", light: 0x556D66, dark: 0xB9D2C7, isWeekend: true)
        }
    }

    private init(_ dayName: String, light: UInt32, dark: UInt32, isWeekend: Bool = false) {
        self.dayName = dayName
        lightAccent = Self.color(light)
        darkAccent = Self.color(dark)
        self.isWeekend = isWeekend
    }

    private static func color(_ rgb: UInt32) -> Color {
        Color(red: Double((rgb >> 16) & 0xFF) / 255,
              green: Double((rgb >> 8) & 0xFF) / 255,
              blue: Double(rgb & 0xFF) / 255)
    }
}
