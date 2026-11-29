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

            Divider()
            HStack {
                ForEach(tabs.indices, id: \.self) { i in
                    Button { tab = i } label: {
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

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "主页", trailing: ["arrow.clockwise", "gearshape"]) { i in
                if i == 0 { showDemoAlert = true } else { showSettings = true }
            }
            ScrollView {
                VStack(spacing: 16) {
                    if showBanner {
                        HStack(alignment: .center, spacing: 12) {
                            Text("仅从官方 GitHub 页面下载 Magisk。未知来源的文件可能具有恶意行为！")
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                            Spacer()
                            Button("不再显示") { showBanner = false }
                                .font(.system(size: 14))
                                .foregroundStyle(.white)
                        }
                        .padding(16)
                        .background(bannerBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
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
                            // Patreon 标记：竖条 + 圆
                            HStack(spacing: 5) {
                                Rectangle()
                                    .fill(Color(red: 0.38, green: 0.38, blue: 0.38))
                                    .frame(width: 5, height: 26)
                                Circle()
                                    .fill(Color(red: 0.38, green: 0.38, blue: 0.38))
                                    .frame(width: 22, height: 22)
                            }
                            Spacer()
                            Text("P")
                                .font(.system(size: 27, weight: .heavy))
                                .italic()
                                .foregroundStyle(Color(red: 0.38, green: 0.38, blue: 0.38))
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
                            Image(systemName: "bird.fill")
                                .font(.system(size: 22))
                            Image(systemName: "cat.fill")
                                .font(.system(size: 22))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
    }

    private var installButton: some View {
        Button { showDemoAlert = true } label: {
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
