import SwiftUI

// 仿 Magisk 的 iOS UI 演示（纯界面，假数据，无任何实际功能）

let magiskBlue = Color(red: 0.13, green: 0.59, blue: 0.95)      // #2196F3
let bannerBlue = Color(red: 0.31, green: 0.66, blue: 0.91)      // #4FA8E9
let cardGray = Color(red: 0.96, green: 0.96, blue: 0.96)        // #F5F5F5
let labelGray = Color(red: 0.46, green: 0.46, blue: 0.46)       // #757575
let uninstallRed = Color(red: 0.76, green: 0.09, blue: 0.36)    // #C2185C

struct ContentView: View {
    @State private var tab = 0

    private let tabs: [(title: String, icon: String, filled: String)] = [
        ("主页", "house", "house.fill"),
        ("超级用户", "shield", "shield.fill"),
        ("日志", "ladybug", "ladybug.fill"),
        ("模块", "puzzlepiece.extension", "puzzlepiece.extension.fill"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case 0: HomeView()
                case 1: SuperuserView()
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
                            Text(tabs[i].title)
                                .font(.caption2)
                        }
                        .foregroundStyle(tab == i ? magiskBlue : labelGray)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                    }
                }
            }
            .background(Color.white)
        }
        .background(Color.white)
    }
}

// 通用页眉：左大标题，右图标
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
        .padding(.top, 10)
        .padding(.bottom, 6)
    }
}

// MARK: - 主页

struct HomeView: View {
    @State private var showBanner = true
    @State private var showSettings = false
    @State private var showDemoAlert = false
    @State private var showInstall = false
    @State private var refreshSpin = 0.0

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "主页", trailing: ["arrow.clockwise", "gearshape"], spin: refreshSpin) { i in
                if i == 0 {
                    withAnimation(.easeInOut(duration: 0.6)) { refreshSpin += 360 }
                } else { showSettings = true }
            }
            ScrollView {
                VStack(spacing: 16) {
                    if showBanner {
                        HStack(alignment: .center, spacing: 12) {
                            Text("仅从官方 GitHub 页面下载 Magisk。未知来源的文件可能具有恶意行为！")
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                            Spacer()
                            Button("不再显示") {
                                withAnimation(.easeInOut(duration: 0.3)) { showBanner = false }
                            }
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                        }
                        .padding(16)
                        .background(bannerBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Magisk 卡片
                    card {
                        HStack(spacing: 12) {
                            Image("MagiskLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                            Text("Magisk")
                                .font(.system(size: 21, weight: .medium))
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

                    // App 卡片
                    card {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(magiskBlue, lineWidth: 2)
                                    .frame(width: 24, height: 38)
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 13))
                                    .foregroundStyle(magiskBlue)
                            }
                            .frame(width: 40, height: 40)
                            Text("App")
                                .font(.system(size: 21, weight: .medium))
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

                    // 卸载按钮
                    Button { showDemoAlert = true } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "trash.fill")
                            Text("卸载 Magisk")
                        }
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(uninstallRed)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.white)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(uninstallRed, lineWidth: 1.5)
                    )

                    // 支持开发
                    card {
                        Text("支持开发")
                            .font(.system(size: 20, weight: .bold))
                        Text("Magisk 将一直保持免费且开源，向开发者捐赠以表示支持。")
                            .font(.system(size: 14))
                            .foregroundStyle(labelGray)
                        HStack {
                            Spacer()
                            Image("PatreonLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 26)
                            Spacer()
                            Image("PayPalLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 26)
                            Spacer()
                        }
                        .padding(.top, 6)
                    }

                    // 关注我们
                    card {
                        Text("关注我们")
                            .font(.system(size: 20, weight: .bold))
                        HStack(spacing: 18) {
                            Text("@topjohnwu")
                                .font(.system(size: 15))
                            Image("TwitterLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 24)
                            Image("GitHubLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 24)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showInstall) { InstallView() }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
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

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(cardGray)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - 安装（演示进度）

struct InstallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var progress = 0.0
    @State private var shownLines = 0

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
                ProgressView(value: progress)
                    .tint(magiskBlue)
                Text(progress < 1 ? "正在安装… \(Int(progress * 100))%" : "安装完成（演示）")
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
                Button(progress < 1 ? "请稍候" : "完成") { dismiss() }
                    .disabled(progress < 1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(progress < 1 ? Color.gray.opacity(0.3) : magiskBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(20)
            .navigationTitle("安装")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                withAnimation(.linear(duration: 3.2)) { progress = 1 }
                for i in lines.indices {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.28) {
                        withAnimation(.easeIn(duration: 0.15)) { shownLines = i + 1 }
                    }
                }
            }
        }
    }
}
