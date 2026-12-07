import Foundation

struct WorkSchedule {
    let phase: String
    let caption: String
    let target: Date
    var completionMessage: String? = nil

    static func isWorkday(_ date: Date, calendar: Calendar) -> Bool {
        (2...6).contains(calendar.component(.weekday, from: date))
    }

    static func nextWorkday(after date: Date, calendar: Calendar) -> Date {
        var nextDay = calendar.date(byAdding: .day, value: 1, to: date)!
        while !isWorkday(nextDay, calendar: calendar) {
            nextDay = calendar.date(byAdding: .day, value: 1, to: nextDay)!
        }
        return nextDay
    }

    static func at(_ now: Date, calendar: Calendar = .current) -> WorkSchedule {
        let isWorkday = isWorkday(now, calendar: calendar)
        func time(_ hour: Int, on date: Date) -> Date {
            calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date)!
        }

        if isWorkday {
            if now < time(8, on: now) { return WorkSchedule(phase: "Chưa tới giờ làm", caption: "Bắt đầu buổi sáng lúc 08:00", target: time(8, on: now)) }
            if now < time(12, on: now) { return WorkSchedule(phase: "Đang làm buổi sáng", caption: "Còn lại tới giờ nghỉ trưa • 12:00", target: time(12, on: now), completionMessage: "Đã 12 giờ rồi, nghỉ trưa thôi anh ơi") }
            if now < time(13, on: now) { return WorkSchedule(phase: "Đang nghỉ trưa", caption: "Bắt đầu buổi chiều lúc 13:00", target: time(13, on: now)) }
            if now < time(17, on: now) { return WorkSchedule(phase: "Đang làm buổi chiều", caption: "Còn lại tới giờ về • 17:00", target: time(17, on: now), completionMessage: "Đã 17 giờ rồi, dọn đồ về thôi anh ơi") }
        }

        let nextDay = nextWorkday(after: now, calendar: calendar)
        return WorkSchedule(phase: isWorkday ? "Đã hết giờ làm" : "Nghỉ cuối tuần", caption: "Còn lại tới 08:00 ngày làm việc tiếp theo", target: time(8, on: nextDay))
    }
}
