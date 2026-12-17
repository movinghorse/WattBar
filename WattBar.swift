import SwiftUI
import Charts

final class Meter: ObservableObject {
    @Published var history = [Sample.read()]
    var now: Sample { history.last! }
    private var timer: Timer?
    deinit { timer?.invalidate() }
    init() {
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            let s = Sample.read()
            let gap = s.date.timeIntervalSince(self.now.date)
            let previous = gap > 0 && gap < 3 ? self.history : []
            self.history = previous.filter { s.date.timeIntervalSince($0.date) <= 60 } + [s]
        }
        t.tolerance = 0.05
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    var openPanel: (() -> Void)?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        if let url = Bundle.main.url(forResource: "WattBar", withExtension: "icns"),
           let icon = NSImage(contentsOf: url) {
            NSApp.applicationIconImage = icon
        }
        #if WINDOW_CHECK
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            guard let window = NSApp.windows.first(where: { $0.title.contains("实时功率") && $0.isVisible }) else { exit(2) }
            window.performClose(nil)
            try? await Task.sleep(for: .seconds(2))
            guard !window.isVisible, NSApp.activationPolicy() == .regular else { exit(3) }
            print("Closed, still running")
            _ = applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
            try? await Task.sleep(for: .seconds(1))
            guard NSApp.windows.contains(where: { $0.isVisible && $0.title.contains("实时功率") }) else { exit(4) }
            print("Reopened")
            exit(0)
        }
        #endif
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        guard let openPanel else { return true }
        openPanel()
        return false
    }
}

@main
struct WattBar: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var meter = Meter()
    init() {
        #if SELF_TEST
        if CommandLine.arguments.contains("--check") {
            let s = Sample.read()
            print("Input", value(s.input), "Load", value(s.load), "Battery", s.battery as Any, "Limit", value(s.limit))
            let off = Sample(["ExternalConnected": false, "PowerTelemetryData": ["SystemLoad": 12500]])
            precondition(off.input == 0 && off.battery == -12.5)
            let low = Sample(["ExternalConnected": true, "PowerTelemetryData": ["SystemLoad": 65000, "SystemPowerIn": 60000]])
            precondition(low.battery == -5 && Sample([:]).load == nil && Sample([:]).battery == nil)
            let idle = Sample(["ExternalConnected": true, "PowerTelemetryData": ["SystemLoad": 12500, "SystemPowerIn": 12500]])
            precondition(idle.status == "未充放电")
            let meter = Meter()
            RunLoop.main.run(until: Date().addingTimeInterval(3.5))
            print("Sample offsets:", meter.history.map { $0.date.timeIntervalSince(meter.history[0].date) })
            precondition(meter.history.count >= 4)
            let charging = Sample(["ExternalConnected": true, "PowerTelemetryData": ["SystemLoad": 12000, "SystemPowerIn": 35000]])
            precondition(charging.battery == 23 && charging.status == "电池净充电")
            let fallback = Sample(["ExternalConnected": false, "Voltage": 12000, "InstantAmperage": -1000])
            precondition(fallback.battery == -12 && fallback.load == 12)
            exit(0)
        }
        #endif
    }
    var body: some Scene {
        Window("WattBar · 实时功率", id: "power") {
            Panel(meter: meter)
                .environmentObject(delegate)
                .onAppear { NSApp.activate(ignoringOtherApps: true) }
        }
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        MenuBarExtra {
            Panel(meter: meter, inMenu: true).environmentObject(delegate)
        } label: {
            let s = meter.now
            Text(s.menuText).monospacedDigit()
        }.menuBarExtraStyle(.window)
    }
}

struct Panel: View {
    @ObservedObject var meter: Meter
    var inMenu = false
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var delegate: AppDelegate
    var body: some View {
        let s = meter.now
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 28, height: 28)
                Text("WattBar").font(.headline)
                Spacer()
                Text(s.plugged == true ? "外接电源" : s.plugged == false ? "电池供电" : "暂无数据")
                if let p = s.percent { Text(String(p) + "%").bold() }
            }
            HStack {
                metric("电源输入", s.input, .primary)
                metric("整机耗电", s.load, .blue)
                metric(s.status, s.battery, .mint)
            }
            Divider()
            HStack {
                Text("最近 60 秒 · W").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("● 耗电").foregroundStyle(.blue)
                Text("● 电池净功率").foregroundStyle(.mint)
            }.font(.caption)
            Chart {
                RuleMark(y: .value("零", 0)).foregroundStyle(.secondary.opacity(0.4))
                ForEach(meter.history, id: \.date) { item in
                    if let w = item.load {
                        LineMark(x: .value("时间", item.date), y: .value("耗电", w), series: .value("曲线", "load")).foregroundStyle(.blue)
                    }
                    if let w = item.battery {
                        LineMark(x: .value("时间", item.date), y: .value("净功率", w), series: .value("曲线", "battery")).foregroundStyle(.mint)
                    }
                }
            }.chartXScale(domain: s.date.addingTimeInterval(-60)...s.date)
                .chartXAxis(.hidden).frame(height: 105)
            HStack {
                Text("电池曲线：正值充电，负值放电")
                Spacer()
                Text(s.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute().second()).monospacedDigit()
            }.font(.caption).foregroundStyle(.secondary)
            Divider()
            HStack {
                if let limit = s.limit { Text("协商功率 " + String(Int(limit)) + " W ·") }
                Text("每秒刷新")
                Spacer()
                if inMenu {
                    Button("打开窗口") {
                        openWindow(id: "power")
                        NSApp.activate(ignoringOtherApps: true)
                    }
                }
                if inMenu {
                    Button("退出") { NSApp.terminate(nil) }
                } else {
                    Button("收起窗口") { NSApp.hide(nil) }
                        .help("保留 Dock 图标和菜单栏监控，点击 Dock 图标重新打开")
                    Button("退出") { NSApp.terminate(nil) }
                        .help("停止监控并退出 WattBar")
                }
            }.font(.caption).foregroundStyle(.secondary)
        }.padding(18).frame(width: 360)
        .onAppear {
            guard !inMenu else { return }
            delegate.openPanel = { [openWindow] in
                NSApp.unhide(nil)
                if let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "power" && ($0.isVisible || $0.isMiniaturized) }) {
                    window.deminiaturize(nil)
                    window.makeKeyAndOrderFront(nil)
                } else {
                    openWindow(id: "power")
                }
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    func metric(_ title: String, _ w: Double?, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value(w)).font(.system(size: 24, weight: .semibold, design: .rounded)).monospacedDigit()
                Text("W").font(.caption)
            }.foregroundStyle(color)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
