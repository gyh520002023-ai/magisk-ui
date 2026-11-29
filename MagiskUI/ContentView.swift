import SwiftUI

// 仿 Magisk 的 iOS UI 演示（纯界面，假数据，无任何实际功能）

let magiskBlue = Color(red: 0.13, green: 0.59, blue: 0.95)
let cardGray = Color(red: 0.95, green: 0.95, blue: 0.95)

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("主页", systemImage: "house.fill") }
            SuperuserView()
                .tabItem { Label("超级用户", systemImage: "shield") }
            LogView()
                .tabItem { Label("日志", systemImage: "ladybug") }
            ModulesView()
                .tabItem { Label("模块", systemImage: "puzzlepiece.extension") }
        }
        .tint(magiskBlue)
    }
}

// MARK: - 主页

struct HomeView: View {
    @State private var showBanner = true
    @State private var showSettings = false
    @State private var showDemoAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if showBanner {
                        HStack(alignment: .top, spacing: 12) {
                            Text("仅从官方 GitHub 页面下载 Magisk。未知来源的文件可能具有恶意行为！")
                                .font(.subheadline)
                                .foregroundStyle(.white)
                            Spacer()
                            Button("不再显示") { showBanner = false }
                                .font(.subheadline)
                                .foregroundStyle(.white)
                        }
                        .padding()
                        .background(Color(red: 0.30, green: 0.69, blue: 0.95))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Magisk 卡片
                    card {
                        HStack(spacing: 12) {
                            Image(systemName: "theatermasks.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(magiskBlue)
                            Text("Magisk")
                                .font(.title2.bold())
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
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 32))
                                .foregroundStyle(magiskBlue)
                            Text("App")
                                .font(.title2.bold())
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
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("卸载 Magisk")
                        }
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.78, green: 0.08, blue: 0.30))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(red: 0.78, green: 0.08, blue: 0.30), lineWidth: 1.5)
                    )

                    // 支持开发
                    card {
                        Text("支持开发")
                            .font(.title3.bold())
                        Text("Magisk 将一直保持免费且开源，向开发者捐赠以表示支持。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack {
                            Spacer()
                            Text("Patreon").font(.headline)
                            Spacer()
                            Text("PayPal").font(.headline).italic()
                            Spacer()
                        }
                        .padding(.top, 4)
                    }

                    // 关注我们
                    card {
                        Text("关注我们")
                            .font(.title3.bold())
                        HStack(spacing: 16) {
                            Text("@topjohnwu")
                            Image(systemName: "bird.fill")
                            Image(systemName: "chevron.left.forwardslash.chevron.right")
                        }
                        .font(.subheadline)
                    }
                }
                .padding()
            }
            .navigationTitle("主页")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showDemoAlert = true } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .alert("演示 UI", isPresented: $showDemoAlert) {
                Button("好", role: .cancel) {}
            } message: {
                Text("这是仿 Magisk 界面的演示，没有实际功能。")
            }
        }
    }

    private var installButton: some View {
        Button { showDemoAlert = true } label: {
            HStack(spacing: 4) {
                Image(systemName: "square.and.arrow.down")
                Text("安装")
            }
            .foregroundStyle(magiskBlue)
        }
    }

    private func infoRows(_ rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(rows, id: \.0) { row in
                HStack(spacing: 8) {
                    Text(row.0).foregroundStyle(.secondary)
                    Text(row.1)
                }
                .font(.subheadline)
            }
        }
        .padding(.leading, 46)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(cardGray)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
