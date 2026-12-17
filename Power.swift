import Foundation
import IOKit

enum Language: String {
    case system, chinese, english

    func usesChinese(_ preferred: String) -> Bool {
        self == .chinese || (self == .system && preferred.lowercased().hasPrefix("zh"))
    }

    func callAsFunction(_ zh: String, _ en: String) -> String {
        usesChinese(Locale.preferredLanguages.first ?? "en") ? zh : en
    }
}

enum MenuDisplay: String {
    case automatic, load, battery, input
}

func value(_ w: Double?) -> String {
    w.map { String(format: "%.1f", abs($0)) } ?? "—"
}

struct Sample {
    let date = Date()
    let input, load, battery, limit: Double?
    let percent: Int?
    let plugged: Bool?

    func status(_ l: Language) -> String {
        guard let battery else { return l("电池功率", "Battery") }
        if abs(battery) < 0.05 { return l("未充放电", "Battery idle") }
        return battery < 0 ? l("电池放电", "Discharging") : l("电池净充电", "Net charge")
    }

    func menuText(_ l: Language, display: MenuDisplay = .automatic) -> String {
        let usage = l("耗 ", "Load ") + value(load) + " W"
        let active = battery.map { abs($0) >= 0.05 } ?? false
        func batteryReading() -> String {
            guard let battery, active else { return l("电池 ", "Battery ") + value(battery) }
            return (battery < 0 ? l("放 ", "−") : l("充 ", "+")) + value(battery)
        }
        switch display {
        case .automatic:
            guard plugged == true, active else { return usage }
            return batteryReading() + "  " + usage
        case .load: return usage
        case .battery: return batteryReading() + " W"
        case .input: return l("输入 ", "Input ") + value(input) + " W"
        }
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
