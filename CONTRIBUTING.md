# 参与 WattBar

报告问题时，请提供 Mac 芯片型号、macOS 版本、WattBar 版本、供电状态、复现步骤及预期和实际读数。请勿粘贴完整的 ioreg 输出、设备序列号或未脱敏截图。

提交改动前请运行 `sh test.sh` 和 `sh build.sh`。修改功率换算时请增加模拟输入和断言，覆盖缺失值、充电和放电。界面改动请在桌面运行 `sh test.sh --window`，并检查菜单栏、主窗口和 Dock 入口。

请说明实际测试机型和系统版本，区分模拟测试和硬件实测。不要提交构建产物、个人签名、证书或本机配置。

## 发布

在 Apple 芯片 Mac 上同步递增 Info.plist 的版本和构建号，运行 `sh package.sh`。仅在持有原始 movinghorse.WattBar 钥匙串密钥的发布机运行 `sh sign-release.sh`。脚本核对公钥、生成并验证签名。不要导出密钥到仓库或为例行更新替换公钥。

用该 ZIP 的 SHA-256 更新 Casks/wattbar.rb。将同一 ZIP、.sha256 和 appcast.xml 一起上传至对应 v版本号 的 GitHub Release，核对后再设为 latest。不要重新压缩；旧客户端依赖 latest/download/appcast.xml。

模拟器启动参数 `--demo` 可显示带标识的模拟充电曲线，仅用于布局检查，真机不包含该模式。

真机验证时，在 Xcode 的 Debug 方案中加入启动参数 `--check-battery`，保持应用在前台至少 30 秒。在控制台核对 `WattBar sample` 的电量、充电状态、低电量模式和样本数，确认样本数递增。移除参数后不再输出。Release 构建不包含该检查。请勿提交个人团队标识、设备标识或描述文件。
