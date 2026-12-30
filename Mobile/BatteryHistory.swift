import Foundation

struct BatteryPoint: Identifiable {
    let date: Date
    let percent: Int
    var id: Date { date }
}

struct BatteryHistory {
    private(set) var points: [BatteryPoint] = []
    static let window: TimeInterval = 3600

    mutating func record(_ level: Float, at date: Date) {
        guard (0...1).contains(level) else {
            points.removeAll()
            return
        }
        if let last = points.last, !(0...90).contains(date.timeIntervalSince(last.date)) {
            points.removeAll()
        }
        points.removeAll { date.timeIntervalSince($0.date) > Self.window || $0.date == date }
        points.append(BatteryPoint(date: date, percent: Int((level * 100).rounded())))
    }

    var change: Int? {
        guard points.count > 1, let first = points.first, let last = points.last else { return nil }
        return last.percent - first.percent
    }
}
