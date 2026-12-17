import SwiftUI
import Sparkle

@MainActor
final class Updates: ObservableObject {
    private var controller: SPUStandardUpdaterController?
    @Published private(set) var canCheck = false
    @Published private(set) var automatic = false
    @Published private(set) var downloads = false
    let brewManaged = Updates.isManaged(path: Bundle.main.bundlePath)

    static func isManaged(path: String, exists: (String) -> Bool = FileManager.default.fileExists(atPath:)) -> Bool {
        path.contains("/Caskroom/wattbar/") ||
            (path == "/Applications/WattBar.app" && ["/opt/homebrew", "/usr/local"].contains {
                exists($0 + "/Caskroom/wattbar")
            })
    }

    func start() {
        #if !SELF_TEST && !WINDOW_CHECK && arch(arm64)
        guard !brewManaged, controller == nil else { return }
        let c = SPUStandardUpdaterController(startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
        controller = c
        c.updater.publisher(for: \.canCheckForUpdates).assign(to: &$canCheck)
        c.updater.publisher(for: \.automaticallyChecksForUpdates).assign(to: &$automatic)
        c.updater.publisher(for: \.automaticallyDownloadsUpdates).assign(to: &$downloads)
        c.startUpdater()
        #endif
    }

    func check() {
        guard canCheck else { return }
        NSApp.activate(ignoringOtherApps: true)
        controller?.checkForUpdates(nil)
    }

    func setChecks(_ enabled: Bool) {
        if !enabled { setDownloads(false) }
        controller?.updater.automaticallyChecksForUpdates = enabled
    }

    func setDownloads(_ enabled: Bool) {
        controller?.updater.automaticallyDownloadsUpdates = enabled
    }
}

struct PreferencesMenu: View {
    @ObservedObject var updates: Updates
    @Binding var language: Language
    @AppStorage("menuDisplay") private var menuDisplay = MenuDisplay.automatic

    var body: some View {
        Menu {
            Picker(language("菜单栏显示", "Menu bar display"), selection: $menuDisplay) {
                Text(language("自动", "Automatic")).tag(MenuDisplay.automatic)
                Text(language("整机耗电", "System load")).tag(MenuDisplay.load)
                Text(language("电池净功率", "Net battery power")).tag(MenuDisplay.battery)
                Text(language("电源输入", "Power input")).tag(MenuDisplay.input)
            }.pickerStyle(.menu)
            Divider()
            Picker(language("语言", "Language"), selection: $language) {
                Text(language("跟随系统", "System default")).tag(Language.system)
                Text("简体中文").tag(Language.chinese)
                Text("English").tag(Language.english)
            }.pickerStyle(.inline)
            Divider()
            Text("WattBar " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""))
            if updates.brewManaged {
                Button(language("复制 Homebrew 升级命令", "Copy Homebrew upgrade command")) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString("brew upgrade --cask movinghorse/wattbar/wattbar", forType: .string)
                }
            } else {
                #if arch(arm64)
                Button(language("检查更新…", "Check for Updates…")) { updates.check() }
                    .disabled(!updates.canCheck)
                Toggle(language("每天自动检查更新", "Check daily"), isOn: Binding(
                    get: { updates.automatic }, set: updates.setChecks))
                Toggle(language("自动下载并安装更新", "Download and install automatically"), isOn: Binding(
                    get: { updates.downloads }, set: updates.setDownloads))
                    .disabled(!updates.automatic)
                #endif
            }
            Link(language("查看发布记录", "View releases"), destination: URL(string: "https://github.com/movinghorse/WattBar/releases")!)
        } label: {
            Image(systemName: "gearshape")
                .accessibilityLabel(language("设置与更新", "Settings and updates"))
        }
        .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        .help(language("设置与更新", "Settings and updates"))
    }
}
