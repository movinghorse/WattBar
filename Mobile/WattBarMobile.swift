import SwiftUI
import Charts
import UIKit

@main
struct WattBarMobile: App {
    var body: some Scene {
        WindowGroup { Dashboard() }
    }
}

struct Dashboard: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("language") private var l = Language.system
    @State private var history = BatteryHistory()
    @State private var state = UIDevice.BatteryState.unknown
    @State private var lowPower = false
    @State private var updated = Date()

    #if targetEnvironment(simulator)
    private let demo = CommandLine.arguments.contains("--demo")
    #endif

    private func refresh() {
        guard phase == .active else { return }
        let device = UIDevice.current
        updated = Date()
        #if targetEnvironment(simulator)
        if demo {
            history = BatteryHistory()
            for step in 0...60 {
                history.record(Float(52 + step / 2) / 100,
                               at: updated.addingTimeInterval(Double(step - 60) * 60))
            }
            state = .charging
            return
        }
        #endif
        history.record(device.batteryLevel, at: updated)
        state = device.batteryState
        lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        #if DEBUG
        if CommandLine.arguments.contains("--check-battery") {
            let level = history.points.last.map { String($0.percent) } ?? "unavailable"
            print("WattBar sample: level=\(level) state=\(status) lowPower=\(lowPower) points=\(history.points.count)")
        }
        #endif
    }

    var body: some View {
        GeometryReader { frame in
            let wide = frame.size.width >= 720 && !typeSize.isAccessibilitySize
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Image(systemName: "bolt.fill").foregroundStyle(.mint)
                        Text("WattBar").font(.title.bold())
                        Spacer()
                        Menu {
                            Picker(l("语言", "Language"), selection: $l) {
                                Text(l("跟随系统", "System default")).tag(Language.system)
                                Text("简体中文").tag(Language.chinese)
                                Text("English").tag(Language.english)
                            }.pickerStyle(.inline)
                        } label: {
                            Image(systemName: "globe").font(.title2).frame(width: 44, height: 44)
                        }.accessibilityLabel(l("语言", "Language"))
                    }
                    #if targetEnvironment(simulator)
                    if demo { Text(l("演示数据", "Demo data")).font(.headline).foregroundStyle(.orange) }
                    #endif
                    let layout = wide ? AnyLayout(HStackLayout(spacing: 24)) : AnyLayout(VStackLayout(spacing: 20))
                    layout {
                        gauge.frame(maxWidth: wide ? 290 : .infinity)
                        trend.frame(maxWidth: .infinity)
                    }
                    HStack {
                        Label(l("低电量模式", "Low Power Mode"), systemImage: "leaf")
                        Spacer()
                        Text(lowPower ? l("已开启", "On") : l("已关闭", "Off"))
                            .foregroundStyle(lowPower ? Color.orange : .secondary)
                    }
                    Divider()
                    Text(l("仅记录前台电量变化。系统未提供实时功率（W）。",
                           "Tracks battery level in the foreground. Live power in watts is unavailable."))
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(22).frame(maxWidth: 1040).frame(maxWidth: .infinity)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .task(id: phase) {
            guard phase == .active else { return }
            UIDevice.current.isBatteryMonitoringEnabled = true
            while !Task.isCancelled {
                refresh()
                do { try await Task.sleep(for: .seconds(30)) } catch { return }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in refresh() }
    }

    private var status: String {
        switch state {
        case .charging: return l("充电中", "Charging")
        case .full: return l("已充满", "Fully charged")
        case .unplugged: return l("电池供电", "On battery")
        default: return l("状态未知", "Status unknown")
        }
    }

    private var gauge: some View {
        let percent = history.points.last?.percent
        return ZStack {
            Circle().stroke(.white.opacity(0.12), lineWidth: 15)
            if let percent, percent > 0 {
                Circle().trim(from: 0, to: CGFloat(percent) / 100)
                    .stroke(LinearGradient(colors: [.cyan, .mint], startPoint: .leading, endPoint: .trailing),
                            style: StrokeStyle(lineWidth: 15, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            VStack(spacing: 8) {
                Image(systemName: state == .charging ? "bolt.fill" : percent == nil ? "questionmark" : "power")
                    .foregroundStyle(.mint)
                Text(percent.map { "\($0)%" } ?? "—").font(.system(size: 52, weight: .bold, design: .rounded))
                Text(status).font(.subheadline).multilineTextAlignment(.center)
            }.foregroundStyle(.white).padding(18).minimumScaleFactor(0.65)
        }.frame(width: 208, height: 208).padding(32).frame(maxWidth: .infinity)
        .background(LinearGradient(colors: [Color(red: 0.07, green: 0.21, blue: 0.38), Color(red: 0.03, green: 0.09, blue: 0.19)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 26))
    }

    private var trend: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(l("最近 1 小时", "Last hour")).font(.headline)
            if history.points.isEmpty {
                ContentUnavailableView(l("暂无电量数据", "Battery level unavailable"), systemImage: "battery.0percent")
                    .frame(minHeight: 140)
            } else {
                Chart {
                    ForEach(history.points) { point in
                        LineMark(x: .value(l("时间", "Time"), point.date), y: .value("%", point.percent))
                            .interpolationMethod(.stepEnd)
                    }
                    if let last = history.points.last {
                        PointMark(x: .value(l("时间", "Time"), last.date), y: .value("%", last.percent))
                    }
                }
                .foregroundStyle(.teal)
                .chartXScale(domain: updated.addingTimeInterval(-BatteryHistory.window)...updated)
                .chartYScale(domain: 0...100)
                .chartYAxis {
                    AxisMarks(values: [0, 50, 100]) { mark in
                        AxisGridLine()
                        if let n = mark.as(Int.self) { AxisValueLabel { Text("\(n)%") } }
                    }
                }.frame(height: 140)
            }
            HStack {
                if let change = history.change {
                    Text(l("变化 ", "Change ") + String(format: "%+d", change) + l(" 个百分点", " pp"))
                }
                Spacer()
                Text(updated, style: .time)
            }.font(.caption).foregroundStyle(.secondary)
        }.padding(20).background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }
}
