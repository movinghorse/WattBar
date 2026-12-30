import Foundation

@main
struct BatteryHistoryTests {
    static func main() {
        let start = Date(timeIntervalSince1970: 0)
        var h = BatteryHistory()
        h.record(0.713, at: start)
        precondition(h.points.first?.percent == 71 && h.change == nil)
        h.record(0.7, at: start)
        precondition(h.points.count == 1)
        h.record(0.8, at: start.addingTimeInterval(30))
        precondition(h.change == 10)
        h.record(0.65, at: start.addingTimeInterval(60))
        precondition(h.change == -5)
        for invalid: Float in [-1, 1.1, .nan] {
            h.record(1, at: start)
            h.record(invalid, at: start.addingTimeInterval(30))
            precondition(h.points.isEmpty)
        }
        for i in 0...121 { h.record(0, at: start.addingTimeInterval(Double(i * 30))) }
        precondition(h.points.count == 121 && h.points.first?.date == start.addingTimeInterval(30))
        h.record(1, at: start.addingTimeInterval(4000))
        precondition(h.points.count == 1 && h.points.last?.percent == 100)
        h.record(0, at: start)
        precondition(h.points.count == 1 && h.points.last?.percent == 0)
        print("Battery history tests passed")
    }
}
