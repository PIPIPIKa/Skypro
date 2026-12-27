import AppKit
import SwiftUI

// MARK: - Bright Minimal Light-Mode Palette

private enum SkyTheme {
    static let canvasTop     = Color(red: 0.988, green: 0.992, blue: 1.000)
    static let canvasBottom  = Color(red: 0.950, green: 0.970, blue: 0.998)
    static let cardFill      = Color.white
    static let cardBorder    = Color(red: 0.87, green: 0.91, blue: 0.96)
    static let panelBorder   = Color(red: 0.80, green: 0.86, blue: 0.94)
    static let inkPrimary    = Color(red: 0.08, green: 0.11, blue: 0.18)
    static let inkSecondary  = Color(red: 0.42, green: 0.47, blue: 0.56)
    static let inkTertiary   = Color(red: 0.56, green: 0.61, blue: 0.69)
    static let skyBlue       = Color(red: 0.10, green: 0.46, blue: 0.99)
    static let emerald       = Color(red: 0.05, green: 0.68, blue: 0.45)
    static let crimson       = Color(red: 0.85, green: 0.20, blue: 0.24)
    static let indigo        = Color(red: 0.36, green: 0.38, blue: 0.96)
}

enum SkyProWindowMetrics {
    static let width: CGFloat        = 372
    static let cornerRadius: CGFloat = 16
}

// MARK: - Reusable Light-Mode Components

private struct StatusPill: View {
    let text: String
    let ready: Bool

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(ready ? SkyTheme.emerald : Color(red: 0.94, green: 0.58, blue: 0.14))
                .frame(width: 6.5, height: 6.5)
            Text(text)
                .font(.system(size: 11.5, weight: .bold))
                .foregroundStyle(ready ? SkyTheme.emerald : Color(red: 0.76, green: 0.44, blue: 0.06))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4.5)
        .background(
            Capsule(style: .continuous)
                .fill(ready
                      ? SkyTheme.emerald.opacity(0.12)
                      : Color(red: 0.99, green: 0.94, blue: 0.85))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            ready
                                ? SkyTheme.emerald.opacity(0.30)
                                : Color(red: 0.94, green: 0.72, blue: 0.36).opacity(0.45),
                            lineWidth: 0.9
                        )
                )
        )
        .fixedSize(horizontal: true, vertical: true)
    }
}

private struct BrightCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(SkyTheme.cardFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .strokeBorder(SkyTheme.cardBorder, lineWidth: 1)
                    )
            )
            .shadow(color: Color(red: 0.12, green: 0.24, blue: 0.48).opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Root SwiftUI Menu-Bar Anchored Panel (Auto-Sized, Zero Clipping)

struct SkyProRootView: View {
    @ObservedObject var vm: SkyProViewModel
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        VStack(spacing: 11) {
            headerBar

            // STRICT GATE LOGIC:
            // Show disclaimer on first launch (or when opened from menu);
            // otherwise only reveal the 2 switches AFTER all 3 prerequisites pass.
            if vm.isDisclaimerVisible {
                disclaimerCard
            } else if vm.allReady {
                unlockedDashboard
            } else {
                setupGateView
            }

            if !vm.isDisclaimerVisible, let toast = vm.toastMessage, !toast.isEmpty {
                toastBanner(message: toast)
            }

            footerBar
        }
        .padding(.top, 14)
        .padding(.horizontal, 14)
        .padding(.bottom, 13)
        .frame(width: SkyProWindowMetrics.width)
        .fixedSize(horizontal: false, vertical: true)
        .background(
            RoundedRectangle(cornerRadius: SkyProWindowMetrics.cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [SkyTheme.canvasTop, SkyTheme.canvasBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SkyProWindowMetrics.cornerRadius, style: .continuous)
                        .strokeBorder(SkyTheme.panelBorder, lineWidth: 1)
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: SkyProWindowMetrics.cornerRadius, style: .continuous))
        .preferredColorScheme(.light)
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 10) {
            if let appIcon = NSApp.applicationIconImage {
                Image(nsImage: appIcon)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .shadow(color: Color(red: 0.06, green: 0.16, blue: 0.40).opacity(0.15), radius: 4, x: 0, y: 1.5)
            }

            VStack(alignment: .leading, spacing: 1.5) {
                HStack(spacing: 5) {
                    Text("Skypro")
                        .font(.system(size: 15.5, weight: .bold))
                        .foregroundStyle(SkyTheme.inkPrimary)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    Text("v\(vm.appVersion) · " + l10n.s("离线", "Offline"))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(SkyTheme.inkTertiary)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .fixedSize(horizontal: true, vertical: false)
                Text(headerSubtitle)
                    .font(.system(size: 11.5))
                    .foregroundStyle(SkyTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            if !vm.disclaimerAccepted {
                StatusPill(
                    text: l10n.s("免责声明", "Notice"),
                    ready: false
                )
            } else {
                StatusPill(
                    text: vm.allReady ? l10n.s("已就绪", "Ready") : l10n.s("未就绪", "Setup"),
                    ready: vm.allReady
                )
            }
        }
    }

    private var headerSubtitle: String {
        if !vm.disclaimerAccepted {
            return l10n.s("请阅读并确认使用声明", "Review disclaimer to continue")
        }
        if vm.showingDisclaimer {
            return l10n.s("软件免责声明与中立定位", "Software disclaimer")
        }
        return vm.allReady
            ? l10n.s("底层镜像 · 内核虚拟 HID", "Window Mirror · Kernel HID")
            : l10n.s("完成授权后自动解锁开关", "Complete setup to unlock")
    }

    // MARK: - Disclaimer Card (First-Launch Gate & Anytime Viewer)

    private var disclaimerCard: some View {
        BrightCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 6) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(SkyTheme.skyBlue)
                    Text(l10n.s("免责声明", "Disclaimer"))
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(SkyTheme.inkPrimary)
                    Spacer()
                }

                Text(l10n.s(
                    "本软件不针对任何特定软件或平台，仅在 macOS 系统边界提供更底层的通用画面获取与内核虚拟点击输入能力。",
                    "Skypro does not target any specific third-party software or platform. It only provides lower-level general-purpose screen mirroring and kernel HID input at the macOS boundary."
                ))
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(SkyTheme.skyBlue)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 9.5)
                .padding(.vertical, 7.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(SkyTheme.skyBlue.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(SkyTheme.skyBlue.opacity(0.20), lineWidth: 0.8)
                        )
                )

                VStack(alignment: .leading, spacing: 6) {
                    disclaimerBullet(
                        title: l10n.s("中立通用 · 零 Hook", "Neutral & Zero-Hook"),
                        detail: l10n.s(
                            "不针对、不逆向、不注入也不修改任何第三方应用，免关 SIP，100% 本地运行。",
                            "Never hooks, injects into, reverse-engineers, or modifies any third-party app. SIP stays enabled; 100% local."
                        )
                    )
                    disclaimerBullet(
                        title: l10n.s("合法合规 · 责任自负", "Lawful Use & Responsibility"),
                        detail: l10n.s(
                            "仅供自有设备技术研究、无障碍与合规自动化使用；请自行遵守法律法规及第三方软件条款，一切使用后果由使用者自行承担。",
                            "For personal research, accessibility, and lawful automation on devices you own. Users are solely responsible for compliance and any consequences."
                        )
                    )
                    disclaimerBullet(
                        title: l10n.s("开源按「现状」提供", "Provided \"AS IS\" (MIT)"),
                        detail: l10n.s(
                            "基于 MIT 协议开源，不对任何特定第三方软件的兼容性或特定用途作担保。",
                            "Open-sourced under MIT without warranty of any kind or guarantee of compatibility with specific apps."
                        )
                    )
                }

                HStack(spacing: 8) {
                    if !vm.disclaimerAccepted {
                        Button(action: { vm.acceptDisclaimer() }) {
                            Text(l10n.s("同意并继续", "Agree & Continue"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6.5)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(SkyTheme.skyBlue)
                                        .shadow(color: SkyTheme.skyBlue.opacity(0.24), radius: 3, x: 0, y: 1.5)
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        Button(action: { vm.quitApp() }) {
                            Text(l10n.s("退出", "Quit"))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(SkyTheme.inkSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6.5)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(Color.white)
                                        .overlay(Capsule().strokeBorder(SkyTheme.cardBorder, lineWidth: 1))
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button(action: { vm.closeDisclaimer() }) {
                            Text(l10n.s("我知道了", "Close"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6.5)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(SkyTheme.skyBlue)
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 12.5)
            .padding(.vertical, 11)
        }
    }

    private func disclaimerBullet(title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Circle()
                .fill(SkyTheme.inkTertiary)
                .frame(width: 4, height: 4)
                .padding(.top, 5.5)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(SkyTheme.inkPrimary)
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(SkyTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - State A: Setup Gate (NO switches exposed until all 3 pass)

    private var setupGateView: some View {
        BrightCard {
            VStack(spacing: 0) {
                prerequisiteRow(
                    symbol: "rectangle.dashed.badge.record",
                    tint: SkyTheme.skyBlue,
                    title: l10n.s("屏幕录制", "Screen Recording"),
                    subtitle: vm.screenRecordingReady
                        ? l10n.s("已就绪", "Ready")
                        : l10n.s("点右侧授权，可把图标直接拖进列表", "Click Grant, or drag Skypro in"),
                    ready: vm.screenRecordingReady,
                    buttonTitle: l10n.s("去授权", "Grant"),
                    busy: false,
                    action: { vm.authorizeScreenRecording() }
                )

                Divider().padding(.horizontal, 13).opacity(0.55)

                prerequisiteRow(
                    symbol: "hand.raised.fingers.spread.fill",
                    tint: SkyTheme.indigo,
                    title: l10n.s("辅助功能", "Accessibility"),
                    subtitle: vm.accessibilityReady
                        ? l10n.s("已就绪", "Ready")
                        : l10n.s("点右侧授权，可把图标直接拖进列表", "Click Grant, or drag Skypro in"),
                    ready: vm.accessibilityReady,
                    buttonTitle: l10n.s("去授权", "Grant"),
                    busy: false,
                    action: { vm.authorizeAccessibility() }
                )

                Divider().padding(.horizontal, 13).opacity(0.55)

                prerequisiteRow(
                    symbol: "cpu.fill",
                    tint: SkyTheme.emerald,
                    title: l10n.s("内核虚拟 HID 驱动", "Kernel Virtual HID"),
                    subtitle: vm.driverSubStatus,
                    ready: vm.vhidReady,
                    buttonTitle: vm.driverActionTitle,
                    busy: vm.isDriverBusy,
                    action: { vm.installOrAuthorizeVHID() }
                )
            }
        }
    }

    private func prerequisiteRow(
        symbol: String,
        tint: Color,
        title: String,
        subtitle: String,
        ready: Bool,
        buttonTitle: String,
        busy: Bool,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                    .fill((ready ? SkyTheme.emerald : tint).opacity(0.13))
                    .frame(width: 32, height: 32)
                Image(systemName: symbol)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(ready ? SkyTheme.emerald : tint)
            }

            VStack(alignment: .leading, spacing: 1.5) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(SkyTheme.inkPrimary)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(ready ? SkyTheme.emerald : SkyTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            if ready {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13.5))
                    Text(l10n.s("已就绪", "Ready"))
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(SkyTheme.emerald)
            } else if busy {
                ProgressView()
                    .controlSize(.small)
                    .frame(width: 60)
            } else {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .background(
                            Capsule(style: .continuous)
                                .fill(SkyTheme.skyBlue)
                                .shadow(color: SkyTheme.skyBlue.opacity(0.24), radius: 3, x: 0, y: 1.5)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    // MARK: - State B: Unlocked Minimal Control Dashboard (2 Core Independent Switches)

    private var unlockedDashboard: some View {
        BrightCard {
            VStack(spacing: 0) {
                featureSwitchRow(
                    symbol: "rectangle.on.rectangle",
                    tint: SkyTheme.skyBlue,
                    title: l10n.s("防截屏窗口镜像", "Window Mirror"),
                    badge: nil,
                    subtitle: mirrorSubtitle,
                    isOn: Binding(
                        get: { vm.mirrorEnabled },
                        set: { vm.setMirrorEnabled($0) }
                    )
                )

                Divider().padding(.horizontal, 13).opacity(0.55)

                featureSwitchRow(
                    symbol: "cpu.fill",
                    tint: SkyTheme.emerald,
                    title: l10n.s("内核虚拟 HID", "Kernel Virtual HID"),
                    badge: "IOHID",
                    subtitle: vhidSubtitle,
                    isOn: Binding(
                        get: { vm.vhidInputEnabled },
                        set: { vm.setVHIDInputEnabled($0) }
                    )
                )
            }
        }
    }

    private func featureSwitchRow(
        symbol: String,
        tint: Color,
        title: String,
        badge: String?,
        subtitle: String,
        isOn: Binding<Bool>
    ) -> some View {
        let active = isOn.wrappedValue
        return HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 9.5, style: .continuous)
                    .fill(active ? tint.opacity(0.14) : Color(red: 0.94, green: 0.95, blue: 0.97))
                    .frame(width: 34, height: 34)
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(active ? tint : SkyTheme.inkSecondary)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(SkyTheme.inkPrimary)
                    if let badge = badge {
                        Text(badge)
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(active ? tint : SkyTheme.inkTertiary)
                            .padding(.horizontal, 5.5)
                            .padding(.vertical, 1.5)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(active ? tint.opacity(0.13) : Color(red: 0.93, green: 0.94, blue: 0.96))
                            )
                    }
                }
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(active ? tint : SkyTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            Toggle("", isOn: isOn)
                .toggleStyle(.switch)
                .controlSize(.regular)
                .tint(tint)
                .labelsHidden()
        }
        .padding(.horizontal, 12.5)
        .padding(.vertical, 10.5)
    }

    private var mirrorSubtitle: String {
        if !vm.mirrorEnabled {
            return l10n.s("已暂停", "Paused")
        }
        if vm.protectedWindows > 0 {
            let n = vm.protectedWindows
            return l10n.s("运行中 · 已镜像 \(n) 个窗口", "Active · \(n) window\(n > 1 ? "s" : "") mirrored")
        }
        return l10n.s("运行中 · 自动识别防截屏窗口", "Active · Watching protected windows")
    }

    private var vhidSubtitle: String {
        if !vm.vhidInputEnabled {
            return l10n.s("已暂停", "Paused")
        }
        return l10n.s("运行中 · 原生内核硬件事件", "Active · Native kernel hardware events")
    }

    // MARK: - Full-Width Non-Truncating Toast Banner

    private func toastBanner(message: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(SkyTheme.inkSecondary)
            Text(message)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(SkyTheme.inkPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7.5)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(red: 0.93, green: 0.95, blue: 0.99))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(SkyTheme.cardBorder, lineWidth: 0.9)
                )
        )
    }

    // MARK: - Minimal Footer (Compact Non-Truncating Status + Test + Copy Logs + Menu)

    private var footerBar: some View {
        HStack(spacing: 7) {
            footerLeadingStatus

            Spacer(minLength: 4)

            if !vm.isDisclaimerVisible && !vm.allReady && !vm.screenRecordingReady {
                Button(action: { vm.restartApp() }) {
                    Text(l10n.s("重启生效", "Restart"))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(SkyTheme.skyBlue)
                        .padding(.horizontal, 8.5)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(SkyTheme.skyBlue.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
                .fixedSize(horizontal: true, vertical: false)
            }

            if !vm.isDisclaimerVisible {
                Button(action: { vm.toggleTestLab() }) {
                    HStack(spacing: 3.5) {
                        Image(systemName: vm.isTestLabRunning ? "xmark.circle.fill" : "scope")
                            .font(.system(size: 10.5, weight: .semibold))
                        Text(vm.isTestLabRunning
                             ? l10n.s("关闭测试", "Close Test")
                             : l10n.s("测试", "Test"))
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(vm.isTestLabRunning ? SkyTheme.crimson : SkyTheme.skyBlue)
                    .padding(.horizontal, 8.5)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(vm.isTestLabRunning ? SkyTheme.crimson.opacity(0.11) : SkyTheme.skyBlue.opacity(0.10))
                            .overlay(
                                Capsule(style: .continuous)
                                    .strokeBorder(
                                        vm.isTestLabRunning ? SkyTheme.crimson.opacity(0.28) : Color.clear,
                                        lineWidth: 0.8
                                    )
                            )
                    )
                }
                .buttonStyle(.plain)
                .fixedSize(horizontal: true, vertical: false)
                .help(vm.isTestLabRunning
                      ? l10n.s("关闭内置测试窗口", "Close built-in test window")
                      : l10n.s("打开内置测试窗口（防截屏与 HID 来源对比）", "Open built-in test window (anti-screenshot & HID source detector)"))

                Button(action: { vm.copyRecentLogs() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 10.5, weight: .medium))
                        Text(l10n.s("复制日志", "Copy Logs"))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(SkyTheme.inkSecondary)
                    .padding(.horizontal, 8.5)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.white)
                            .overlay(Capsule().strokeBorder(SkyTheme.cardBorder, lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
                .fixedSize(horizontal: true, vertical: false)
            }

            Menu {
                if !vm.allReady {
                    Button(l10n.s("刷新状态", "Refresh Status")) { vm.manualRefresh() }
                    Divider()
                }

                Menu(l10n.s("语言 / Language", "Language / 语言")) {
                    Button(action: { l10n.setLanguage(.auto) }) {
                        if l10n.setting == .auto {
                            Label(l10n.systemAutoLabel, systemImage: "checkmark")
                        } else {
                            Text(l10n.systemAutoLabel)
                        }
                    }
                    Button(action: { l10n.setLanguage(.zh) }) {
                        if l10n.setting == .zh {
                            Label("简体中文", systemImage: "checkmark")
                        } else {
                            Text("简体中文")
                        }
                    }
                    Button(action: { l10n.setLanguage(.en) }) {
                        if l10n.setting == .en {
                            Label("English", systemImage: "checkmark")
                        } else {
                            Text("English")
                        }
                    }
                }

                Button(l10n.s("免责声明", "Disclaimer")) {
                    vm.openDisclaimer()
                }
                .disabled(vm.isDisclaimerVisible)

                Divider()
                Button(vm.isTestLabRunning
                       ? l10n.s("关闭测试面板", "Close Test Lab")
                       : l10n.s("打开测试面板 (SkyproTester)", "Open Test Lab (SkyproTester)")) {
                    vm.toggleTestLab()
                }
                Button(l10n.s("复制运行日志", "Copy Logs")) { vm.copyRecentLogs() }
                Button(l10n.s("打开日志文件", "Open Log File")) { vm.openPrivateLog() }
                Divider()
                Button(l10n.s("一键卸载内核驱动…", "Uninstall Kernel Driver…")) { vm.requestUninstallVHID() }
                    .disabled(vm.isDriverBusy)
                Divider()
                Button(l10n.s("重启 Skypro", "Restart Skypro")) { vm.restartApp() }
                Button(l10n.s("退出 Skypro", "Quit Skypro")) { vm.quitApp() }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 15))
                    .foregroundStyle(SkyTheme.inkSecondary)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .padding(.horizontal, 2)
    }

    private var footerLeadingStatus: some View {
        Text(footerStatusText)
            .font(.system(size: 11))
            .foregroundStyle(SkyTheme.inkSecondary)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }

    private var footerStatusText: String {
        if vm.isDisclaimerVisible {
            return l10n.s("MIT 开源 · 离线版", "MIT Open Source · Offline")
        }
        if !vm.allReady {
            return l10n.s("等待授权", "Setup")
        }
        if vm.mirrorEnabled && vm.vhidInputEnabled {
            return l10n.s("运行正常", "Running")
        }
        if vm.mirrorEnabled {
            return l10n.s("仅镜像", "Mirror Only")
        }
        if vm.vhidInputEnabled {
            return l10n.s("仅虚拟 HID", "HID Only")
        }
        return l10n.s("已暂停", "Paused")
    }
}
