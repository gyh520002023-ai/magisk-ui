import SwiftUI

let magiskBlue = Color(red: 0.13, green: 0.59, blue: 0.95)
let bannerBlue = Color(red: 0.31, green: 0.66, blue: 0.91)
let cardGray = Color(red: 0.96, green: 0.96, blue: 0.96)
let labelGray = Color(red: 0.46, green: 0.46, blue: 0.46)
let uninstallRed = Color(red: 0.76, green: 0.09, blue: 0.36)

// MARK: - 主框架

struct ContentView: View {
    @State private var tab = 0
    @EnvironmentObject private var toast: ToastCenter

    private let tabs: [(icon: String, filled: String, label: String)] = [
        ("house", "house.fill", "主页"),
        ("shield", "shield.fill", "超级用户"),
        ("doc.text", "doc.text.fill", "日志"),
        ("puzzlepiece.extension", "puzzlepiece.extension.fill", "模块"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                Group {
                    switch tab {
                    case 0: HomeView()
                    case 1: SuperuserView(tab: $tab)
                    case 2: LogView()
                    default: ModulesView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .id(tab)
                .transition(.opacity.combined(with: .offset(y: 8)))
                .animation(.easeInOut(duration: 0.2), value: tab)

                Divider()
                HStack {
                    ForEach(tabs.indices, id: \.self) { i in
                        Button { withAnimation(.easeInOut(duration: 0.2)) { tab = i } } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tab == i ? tabs[i].filled : tabs[i].icon)
                                    .font(.system(size: 22))
                                Text(tabs[i].label)
                                    .font(.system(size: 11))
                            }
                            .foregroundStyle(tab == i ? magiskBlue : labelGray)
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 6)
                .background(Color.white)
            }
            .background(Color.white)

            if let msg = toast.message {
                Text(msg)
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(Color.black.opacity(0.85))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 78)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onTapGesture { toast.message = nil }
            }
        }
    }
}

// MARK: - 页眉

struct PageHeader: View {
    let title: String
    var trailing: [String] = []
    var spin: Double = 0
    var onTap: (Int) -> Void = { _ in }

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 24, weight: .bold))
            Spacer()
            ForEach(trailing.indices, id: \.self) { i in
                Button { onTap(i) } label: {
                    Image(systemName: trailing[i])
                        .font(.system(size: 22))
                        .foregroundStyle(.black)
                        .rotationEffect(.degrees(i == 0 ? spin : 0))
                }
                .padding(.leading, 18)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 8)
    }
}

// MARK: - 主页

struct HomeView: View {
    @State private var showBanner = true
    @State private var showSettings = false
    @State private var showInstall = false
    @State private var showUninstall = false
    @State private var refreshSpin = 0.0
    @EnvironmentObject private var toast: ToastCenter

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "主页", trailing: ["arrow.clockwise", "gearshape"], spin: refreshSpin) { i in
                if i == 0 {
                    withAnimation(.easeInOut(duration: 0.6)) { refreshSpin += 360 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                        toast.show("已是最新版本")
                    }
                } else { showSettings = true }
            }
            ScrollView {
                VStack(spacing: 14) {
                    if showBanner {
                        VStack(alignment: .leading, spacing: 10) {
                            Button { toast.show("已打开 github.com/topjohnwu/Magisk（演示）") } label: {
                                Text("仅从官方 GitHub 页面下载 Magisk：github.com/topjohnwu/Magisk")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.leading)
                            }
                            HStack {
                                Spacer()
                                Button("不再显示") {
                                    withAnimation(.easeInOut(duration: 0.3)) { showBanner = false }
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white)
                            }
                        }
                        .padding(16)
                        .background(bannerBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Magisk 卡片
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image("MagiskLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                            Text("Magisk")
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundStyle(magiskBlue)
                            Spacer()
                            installButton
                        }
                        infoRows([
                            ("当前", "30.7 (30700)"),
                            ("Zygisk", "是"),
                            ("Ramdisk", "是"),
                        ])
                    }
                    .padding(16)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    // App 卡片
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.black, lineWidth: 2)
                                    .frame(width: 30, height: 40)
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 15))
                                    .foregroundStyle(.black)
                            }
                            .frame(width: 40, height: 40)
                            Text("App")
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundStyle(magiskBlue)
                            Spacer()
                            installButton
                        }
                        infoRows([
                            ("最新", "30.7 (30700)"),
                            ("当前", "30.7 (30700)"),
                            ("包名", "com.topjohnwu.magisk"),
                        ])
                    }
                    .padding(16)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .onTapGesture { toast.show("App 已是最新版本") }

                    // 卸载按钮
                    Button { showUninstall = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "trash")
                            Text("卸载 Magisk")
                        }
                        .font(.system(size: 15))
                        .foregroundStyle(uninstallRed)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.white)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(uninstallRed, lineWidth: 1)
                    )

                    // 支持开发
                    VStack(alignment: .leading, spacing: 10) {
                        Text("支持开发")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(magiskBlue)
                        HStack {
                            Spacer()
                            Button { toast.show("感谢支持！已打开 Patreon（演示）") } label: {
                                Image("PatreonLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 26)
                            }
                            Spacer()
                            Button { toast.show("感谢支持！已打开 PayPal（演示）") } label: {
                                Image("PayPalLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 26)
                            }
                            Spacer()
                        }
                        .padding(.top, 6)
                    }
                    .padding(16)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    // 关注我们
                    VStack(alignment: .leading, spacing: 10) {
                        Text("关注我们")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(magiskBlue)
                        HStack(spacing: 18) {
                            Text("@topjohnwu")
                                .font(.system(size: 15))
                            Button { toast.show("已打开 Twitter @topjohnwu（演示）") } label: {
                                Image("TwitterLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 24)
                            }
                            Button { toast.show("已打开 GitHub topjohnwu（演示）") } label: {
                                Image("GitHubLogo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 24)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showInstall) { InstallView() }
        .sheet(isPresented: $showUninstall) { UninstallView() }
    }

    private var installButton: some View {
        Button { showInstall = true } label: {
            HStack(spacing: 5) {
                Image(systemName: "tray.and.arrow.down")
                    .font(.system(size: 18))
                Text("安装")
                    .font(.system(size: 15))
            }
            .foregroundStyle(magiskBlue)
        }
    }

    private func infoRows(_ rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(rows, id: \.0) { row in
                HStack(spacing: 12) {
                    Text(row.0)
                        .foregroundStyle(labelGray)
                        .lineLimit(1)
                        .fixedSize()
                        .frame(width: 72, alignment: .leading)
                    Text(row.1)
                }
                .font(.system(size: 14))
            }
        }
        .padding(.leading, 52)
    }
}

// MARK: - 安装流程

struct InstallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    @State private var step = 0 // 0 选项 1 安装中 2 完成
    @State private var method = 0
    @State private var keepVerity = false
    @State private var recoveryMode = false
    @State private var progress = 0.0
    @State private var shownLines = 0

    private let methods = ["直接安装（推荐）", "修补文件", "安装到未使用的插槽（OTA 后）"]
    private let lines = [
        "********************",
        "Magisk 30.7 Installer",
        "********************",
        "- Device is system-as-root",
        "- Unpacking boot image",
        "- Checking ramdisk status",
        "- Stock boot image detected",
        "- Patching ramdisk",
        "- Repacking boot image",
        "- Flashing new boot image",
        "- All done!",
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                if step == 0 {
                    Text("选项")
                        .font(.system(size: 17, weight: .semibold))
                    Toggle("保留 AVB 2.0/dm-verity", isOn: $keepVerity)
                    Toggle("恢复模式", isOn: $recoveryMode)
                    Text("修补方法")
                        .font(.system(size: 17, weight: .semibold))
                        .padding(.top, 8)
                    ForEach(methods.indices, id: \.self) { i in
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) { method = i }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: method == i ? "largecircle.fill.circle" : "circle")
                                    .foregroundStyle(method == i ? magiskBlue : labelGray)
                                Text(methods[i])
                                    .foregroundStyle(.black)
                                Spacer()
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) { step = 1 }
                        startInstall()
                    } label: {
                        Text("下一步")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(magiskBlue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .contentShape(RoundedRectangle(cornerRadius: 10))
                    }
                } else {
                    ProgressView(value: progress)
                        .tint(magiskBlue)
                    Text(step == 1 ? "正在安装… \(Int(progress * 100))%" : "安装成功")
                        .font(.system(size: 15, weight: .medium))
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(lines.prefix(shownLines).enumerated()), id: \.offset) { _, line in
                                Text(line)
                                    .font(.system(size: 12, design: .monospaced))
                                    .transition(.opacity)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Spacer()
                    if step == 2 {
                        Text("重启设备后生效（演示）")
                            .font(.system(size: 14))
                            .foregroundStyle(labelGray)
                        HStack(spacing: 12) {
                            Button { dismiss() } label: {
                                Text("稍后")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(magiskBlue, lineWidth: 1))
                                    .foregroundStyle(magiskBlue)
                                    .contentShape(RoundedRectangle(cornerRadius: 10))
                            }
                            Button {
                                dismiss()
                                toast.show("正在重启…（演示）")
                            } label: {
                                Text("重启")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(magiskBlue)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .contentShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }
            .padding(20)
            .navigationTitle("安装")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func startInstall() {
        withAnimation(.linear(duration: 3.2)) { progress = 1 }
        for i in lines.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.28) {
                withAnimation(.easeIn(duration: 0.15)) { shownLines = i + 1 }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.3) {
            withAnimation(.easeInOut(duration: 0.25)) { step = 2 }
        }
    }
}

// MARK: - 卸载流程

struct UninstallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    @State private var step = 0 // 0 确认 1 卸载中 2 完成
    @State private var progress = 0.0

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                if step == 0 {
                    Text("卸载 Magisk")
                        .font(.system(size: 18, weight: .semibold))
                    Text("选择卸载方式：完全卸载将恢复原厂镜像并删除所有模块和数据；恢复镜像仅还原 boot 镜像。")
                        .font(.system(size: 14))
                        .foregroundStyle(labelGray)
                    Button { startUninstall() } label: {
                        Text("完全卸载")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(uninstallRed)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .contentShape(RoundedRectangle(cornerRadius: 10))
                    }
                    Button { startUninstall() } label: {
                        Text("恢复镜像")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(uninstallRed, lineWidth: 1))
                            .foregroundStyle(uninstallRed)
                            .contentShape(RoundedRectangle(cornerRadius: 10))
                    }
                    Spacer()
                } else if step == 1 {
                    ProgressView(value: progress)
                        .tint(uninstallRed)
                    Text("正在卸载… \(Int(progress * 100))%")
                        .font(.system(size: 15, weight: .medium))
                    Spacer()
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.green)
                    Text("卸载完成（演示）")
                        .font(.system(size: 17, weight: .semibold))
                    Text("重启设备后生效。")
                        .foregroundStyle(labelGray)
                    Spacer()
                    Button { dismiss() } label: {
                        Text("完成")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(magiskBlue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .contentShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(20)
            .navigationTitle("卸载")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func startUninstall() {
        withAnimation(.easeInOut(duration: 0.25)) { step = 1 }
        withAnimation(.linear(duration: 2.2)) { progress = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.easeInOut(duration: 0.25)) { step = 2 }
            toast.show("Magisk 已卸载（演示）")
        }
    }
}
