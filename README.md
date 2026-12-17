<p align="center"><img src="WattBar.png" width="112" alt="WattBar"></p>

# WattBar

A native macOS menu bar monitor for power input, system load and battery charging.

**充电器给了多少电？电脑用了多少？还有多少充进了电池？** WattBar 在菜单栏和独立窗口中显示这三项读数，每秒采样，并绘制最近 60 秒的耗电与电池净功率曲线。界面为简体中文。

## 读懂瓦数

| 指标 | 示例 | 含义 |
| --- | ---: | --- |
| 协商功率 | 60 W | 系统报告的适配器供电档位，并非实时输入 |
| 电源输入 | 57 W | 电脑侧接收的功率，不包含墙插到电脑间的转换损耗 |
| 整机耗电 | 18 W | 系统自身消耗 |
| 电池净充电 | 39 W | 本例为 57 − 18；若耗电超过输入，电池也会放电 |

菜单栏的「充」「放」显示功率绝对值，曲线上的负值表示放电。点击菜单栏可查看详情。收起窗口后监控继续，点 Dock 图标重新打开；退出应用后采样停止。

## 安装

适用于搭载 Apple 芯片的 MacBook，构建目标为 macOS 14.0 及以上。已在 M5 Pro 机型验证采样；不同机型和系统版本提供的字段可能不同。未验证 Intel、台式 Mac 或所有旧版系统。

推荐从源码构建。需要 Xcode 16 或更新版本及 macOS SDK，无第三方依赖。

```sh
git clone https://github.com/movinghorse/WattBar.git
cd WattBar
sh test.sh
sh build.sh
open .build/WattBar.app
```

也可从 [Releases](https://github.com/movinghorse/WattBar/releases) 下载同一版本的 arm64 ZIP 和对应的 .sha256 文件，在下载目录校验：

```sh
shasum -a 256 -c WattBar-1.2.1-arm64.zip.sha256
```

校验通过后解压，将 WattBar.app 拖入「应用程序」。预编译包仅使用 ad hoc 签名，没有 Apple Developer ID 签名或公证，macOS 可能阻止打开。遇到这种情况，请按上面的步骤本地构建。

## 数据与隐私

使用 IOKit 读取 AppleSmartBattery 的本机遥测数据。优先用输入减去系统负载估算净功率；字段缺失时尝试电池功率或电压与电流的乘积。缺失值显示为「—」。系统传感器更新可能慢于采样频率，连续读数相同属可能情况。

应用不联网，无账户、广告或分析 SDK。曲线数据只保存在内存中，长时间休眠后重新开始记录。不能用来鉴定线材规格或替代外接功率计。

## Development

Run `sh test.sh` for sample calculations and timer checks. Use `sh test.sh --window` in a graphical session to exercise window close/reopen. Run `sh package.sh` to build a host-architecture ZIP and checksum in `dist/`.

[贡献指南](CONTRIBUTING.md) · [安全反馈](SECURITY.md) · [更新记录](CHANGELOG.md) · [MIT License © 2026 movinghorse](LICENSE)
