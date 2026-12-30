<p align="center"><img src="WattBar.png" width="96" alt="WattBar"></p>

# WattBar

**简体中文** · [English](README.en.md) · [下载最新版](https://github.com/movinghorse/WattBar/releases/latest) · [MIT](LICENSE)

WattBar 在 Mac 菜单栏显示整机耗电和电池充放电功率。点开面板，可以查看电源实际输入、协商功率，以及最近 60 秒的曲线。每秒采样一次，无需联网。

<p align="center">
  <img src="docs/images/charging.png" width="46%" alt="充电中：输入 26.8 W，整机耗电 10.6 W，电池净充电 16.1 W">
  <img src="docs/images/full.png" width="46%" alt="满电时：输入和整机耗电均为 31.6 W，电池净功率为零">
</p>

**为什么接了 90 W 的电源，却只显示 31.6 W？** 右图的 90 W 是供电协商档位。电池已满，此时电脑只需要 31.6 W，电池净功率为零。左图是较早版本的充电实测：电源同时为整机和电池供电。

## iPhone 和 iPad（源码预览）

支持 iOS 17 和 iPadOS 17 及以上。手机和窄窗口上下排列，宽窗口并排显示。移动端使用系统提供的电量、充电状态和低电量模式，显示最近一小时的电量曲线和记录期间的百分点变化。无法获取实时瓦数和适配器协商功率。模拟器可能没有电量数据。

应用在前台每 30 秒采样一次，状态变化时也会刷新。记录仅保存在内存中，读数缺失或采样间隔超过 90 秒时重新记录。退出后清空。

用 Xcode 16 或更新版本打开 `WattBar.xcodeproj`，选择 WattBar 和 iPhone 或 iPad 模拟器运行。真机运行需在 Signing & Capabilities 选择自己的 Team，必要时修改 Bundle Identifier。也可以运行 `sh build-mobile.sh` 验证模拟器构建，或 `sh build-mobile.sh iphoneos` 验证未签名的真机构建。下方 Homebrew、ZIP 和自动更新仅适用于 macOS。

## 安装

支持 Apple 芯片 MacBook，目标系统为 macOS 14 或更新版本，已在 M5 Pro 上验证采样。默认跟随系统语言，可从主窗口或菜单栏面板的齿轮切换简体中文和 English。选择会保留，系统和 Sparkle 对话框使用系统语言。

### 从旧版升级

1.2.1 及更早版本需要先手动替换一次，或通过下方 Homebrew 命令升级。自 1.3.0 起，直接安装的版本可在齿轮菜单里检查更新、开启每日检查，并选择自动下载安装。检测到 Homebrew 管理时，菜单改为复制升级命令。

### Homebrew

使用本项目维护的第三方 tap，首次安装时执行：

```sh
brew tap movinghorse/wattbar https://github.com/movinghorse/WattBar.git
brew install --cask movinghorse/wattbar/wattbar
open -a WattBar
```

升级用 `brew upgrade --cask movinghorse/wattbar/wattbar`，卸载用 `brew uninstall --cask movinghorse/wattbar/wattbar`。如果已手动安装，请先退出并移走原来的应用，避免安装冲突。

### 手动下载

从 [Releases](https://github.com/movinghorse/WattBar/releases) 下载 arm64 ZIP 和对应的 .sha256 文件。以 v1.4.0 为例，在下载目录执行：

```sh
shasum -a 256 -c WattBar-1.4.0-arm64.zip.sha256
```

校验通过后解压，将 WattBar.app 拖进「应用程序」。

**签名说明：** Homebrew 和手动下载使用同一份预编译包。目前仅有 ad hoc 签名，没有 Apple Developer ID 签名及公证。若 macOS 阻止打开，请从源码构建。

### 源码构建

需要 Xcode 16 或更新版本及 macOS SDK，首次构建会下载并校验 [Sparkle](https://sparkle-project.org/) 更新框架。

```sh
git clone https://github.com/movinghorse/WattBar.git
cd WattBar
sh test.sh
sh build.sh
open .build/WattBar.app
```

## 读懂功率

- **电源输入**：电脑端收到的功率，不包含适配器的转换损耗。
- **整机耗电**：电脑运行消耗的功率。蓝线表示耗电，绿色曲线表示电池净功率。
- **电池净功率**：优先用输入减去整机耗电，正值充电，负值放电。菜单栏的「充」「放」显示绝对值。各项单独四舍五入，可能相差 0.1 W。

在齿轮菜单的「菜单栏显示」中，默认的「自动」模式显示整机耗电，接电且电池正在充放电时还会显示电池净功率。要节省空间，可以只显示整机耗电、电池净功率或电源输入。拔掉电源后，电源输入显示 0.0 W。选择会保留，面板仍显示全部读数。

收起窗口后继续监控，点 Dock 图标可重开；退出应用停止采样。

## 数据与隐私

通过 IOKit 读取本机 AppleSmartBattery 数据。输入或负载缺失时，尝试使用电池功率或电压与电流的乘积。缺失读数显示为「—」。系统传感器可能慢于采样频率，因此连续几秒的读数可能相同。不同机型提供的字段不同，不能用这些读数鉴定线材或替代外接功率计。

无需账号。检查更新时 Sparkle 会访问 GitHub，验证更新清单和安装包的签名，不上传功率读数。曲线只保存在内存中，长时间休眠后重新记录。

## 参与开发

`sh test.sh` 检查功率换算和采样定时器；在桌面会话中运行 `sh test.sh --window` 可额外验证窗口关闭与重开。`sh package.sh` 在 `dist/` 生成当前架构的 ZIP 和 SHA-256 文件。

[贡献指南](CONTRIBUTING.md) · [安全反馈](SECURITY.md) · [更新记录](CHANGELOG.md) · [MIT License © 2026 movinghorse](LICENSE)
