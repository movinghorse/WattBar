import Foundation
import IOKit

func value(_ w: Double?) -> String {
    w.map { String(format: "%.1f", abs($0)) } ?? "—"
}

struct Sample {
    let date = Date()
    let input, load, battery, limit: Double?
    let percent: Int?
    let plugged: Bool?

    var status: String {
        guard let battery else { return "电池功率" }
        if abs(battery) < 0.05 { return "未充放电" }
        return battery < 0 ? "电池放电" : "电池净充电"
    }

    var menuText: String {
        let usage = "耗 " + value(load) + " W"
        guard plugged == true, let battery, abs(battery) >= 0.05 else { return usage }
        return (battery < 0 ? "放 " : "充 ") + value(battery) + "  " + usage
    }

    init(_ props: [String: Any]) {
        let t = props["PowerTelemetryData"] as? [String: Any] ?? [:]
        func watts(_ key: String) -> Double? {
            guard let n = t[key] as? NSNumber else { return nil }
            let value = Double(n.int64Value) / 1000
            return abs(value) <= 500 ? value : nil
        }
        let ac = props["ExternalConnected"] as? Bool
        plugged = ac
        percent = (props["CurrentCapacity"] as? NSNumber)?.intValue
        let adapter = props["AdapterDetails"] as? [String: Any]
        limit = ac == true ? (adapter?["Watts"] as? NSNumber)?.doubleValue : nil
        let supply = ac == false ? 0.0 : watts("SystemPowerIn").flatMap { $0 >= 0 ? $0 : nil }
        let system = watts("SystemLoad").flatMap { $0 >= 0 ? $0 : nil }
        input = supply
        var net = watts("BatteryPower")
        if let s = supply, let l = system { net = s - l }
        if net == nil, let v = props["Voltage"] as? NSNumber,
           let i = props["InstantAmperage"] as? NSNumber {
            net = v.doubleValue * Double(i.int32Value) / 1_000_000
        }
        battery = net
        load = system ?? (ac == false ? net.map { abs($0) } : nil)
    }

    static func read() -> Sample {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return Sample([:]) }
        defer { IOObjectRelease(service) }
        var dict: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &dict, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let values = dict?.takeRetainedValue() as? [String: Any] else { return Sample([:]) }
        return Sample(values)
    }
}
