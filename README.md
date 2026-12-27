# Skypro 离线版

**简体中文** · [English](README.en.md) · [离线范围与验证方法](docs/OFFLINE.md)

`PIPIPIKa/Skypro` 的 `offline/0.0.7` 分支基于 `tu95/Skypro` v0.0.7。它保留 macOS 窗口镜像、虚拟键鼠、本机控制接口和测试面板，移除了应用内更新检查、下载和安装功能。构建和安装脚本也不再联网获取驱动。

**虚拟键鼠仍依赖 Karabiner 驱动。** 完整构建需要在本机准备好驱动包。仓库不包含该二进制文件。

## 离线构建

准备一台运行 macOS 13 或更高版本的 Apple Silicon Mac，预先安装包含 Swift、Clang 和 macOS SDK 的 Xcode 或命令行工具。测试还需 Python 3。保持系统完整性保护（SIP）开启。

1. 确认使用的是 `offline/0.0.7` 分支。上游发布的应用不包含本分支的改动。
2. 将已有的 `Karabiner-DriverKit-VirtualHIDDevice-9.0.0.pkg` 原样放到 `resources/` 或仓库根目录。两个位置都有时优先使用 `resources/`。如果已有可信的 v0.0.7 完整应用包，可从其 `Contents/Resources/` 取出该文件。
3. 在仓库根目录运行以下命令。第一行构建应用，第二行验证应用包的签名完整性。

```sh
make build
codesign --verify --deep --strict --verbose=2 Skypro.app
```

[打包脚本](scripts/bundle_driver.sh)核对驱动的 SHA-256 和 Developer ID Installer 签名团队（`G43BCU2T37`）。[安装脚本](scripts/install_vhid.sh)在安装驱动包前再次校验。默认构建若缺包或校验失败会停止，请核对本地文件的来源和版本。驱动包预期的 SHA-256 如下。

```text
854caad5ccd5bbcd06614bb7421b2202f328816cc3a14cb0a7fbb80c680fcc24
```

可选运行 `make test` 重新构建并执行单元测试，在 macOS 图形会话中可运行 `make test-ui`。两者都无法代替授权后的实机验证。

## 安装与权限

- 构建过程只在仓库中生成 `Skypro.app`，不会安装系统驱动。应用默认采用临时签名（ad hoc），签名完整性检查无法确认发布者身份。若 macOS 提示风险，请先核实来源。
- 此分支沿用上游的应用标识和文件名。如已安装上游版本，请先退出并备份原应用，再将构建产物复制到“应用程序”。打开后核对面板中的“离线”标记，避免同时运行两个版本。
- 先阅读应用内声明，再决定是否授予屏幕录制和辅助功能权限。虚拟键鼠驱动及后台服务的安装需要管理员批准。按系统提示允许驱动扩展，相关权限和驱动就绪后再测试。仅在有权操作的设备和应用中使用。
- 如需卸载驱动，先在面板选择「⋯ → 一键卸载内核驱动…」。单独移除应用文件会留下系统组件。

## 隐私与更新

**测试窗口只使用虚构数据。** 测试器会把该窗口的按键和输入框全文以明文写到 `~/Library/Logs/SkyproTester/tester_events.log`，无需点击发送。关闭测试器后日志仍可保留。点击「清空日志」或重新启动测试器会清空该文件。

窗口和输入状态通过本机 Unix 套接字传递。保留本地诊断计数供面板、接口和测试使用。离线改动仅覆盖本仓库的代码，无法约束 macOS 自身的安全检查、第三方驱动或其他连接本机接口的软件。详细边界见[离线说明](docs/OFFLINE.md)。

应用不会提示新版本。更新时需手动审阅上游变更，尤其是联网代码、安装脚本和驱动依赖，再重新构建、验证并替换应用。

## 来源与许可

Skypro 由 tu95 创建，原始代码版权所有 © 2026 tu95，采用 [MIT 许可证](LICENSE)，按现状提供。感谢上游贡献者 sangcodex、Astro0701、hnzqcxy、yishu-ziyu 和 wmc837911722-del。第三方驱动 `Karabiner-DriverKit-VirtualHIDDevice` 由 Fumihiko Takayama（pqrs-org）开发，适用其自身的许可条款。
