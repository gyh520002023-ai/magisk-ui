import SwiftUI

// MARK: - 超级用户

struct SuperuserView: View {
    @State private var apps: [(name: String, pkg: String, color: Color, on: Bool)] = [
        ("[SharedUser] Termux user", "com.termux:10200", .black, true),
        ("Aurora Store", "com.aurora.store", .purple, true),
        ("Shizuku", "moe.shizuku.privileged.api", .blue, true),
        ("MT 管理器", "bin.mt.plus", .orange, true),
        ("Scene5", "com.omarea.vtools", .teal, false),
        ("Icebox", "com.catchingnow.icebox", .indigo, false),
    ]

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "超级用户")
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(apps.indices, id: \.self) { i in
                        HStack(spacing: 14) {
                            Circle()
                                .fill(apps[i].color)
                                .frame(width: 46, height: 46)
                                .overlay(
                                    Text(String(apps[i].name.prefix(1)))
                                        .foregroundStyle(.white)
                                        .font(.system(size: 19, weight: .semibold))
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(apps[i].name)
                                    .font(.system(size: 16, weight: .medium))
                                Text(apps[i].pkg)
                                    .font(.system(size: 12))
                                    .foregroundStyle(labelGray)
                            }
                            Spacer()
                            Toggle("", isOn: $apps[i].on)
                                .labelsHidden()
                                .tint(magiskBlue)
                        }
                        .padding(16)
                        .background(cardGray)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
    }
}

// MARK: - 日志

struct LogView: View {
    @State private var tab = 0
    @State private var showDemoAlert = false

    private let magiskLog = [
        "11-29 22:47:01.123  1024  1024 I Magisk  : Magisk 30.7 (30700) daemon started",
        "11-29 22:47:01.234  1024  1024 I Magisk  : * Device API level: 35",
        "11-29 22:47:01.345  1024  1024 I Magisk  : * CPU ABI: arm64-v8a",
        "11-29 22:47:01.456  1024  1024 I Magisk  : * post-fs-data mode running",
        "11-29 22:47:01.567  1024  1024 I Magisk  : * Unlocking device block",
        "11-29 22:47:01.678  1024  1024 I Magisk  : * Mounting mirrors",
        "11-29 22:47:02.789  1024  1024 I Magisk  : * Zygisk enabled",
        "11-29 22:47:02.890  1024  1024 I Magisk  : * DenyList is not enforced",
        "11-29 22:47:03.001  1024  1024 I Magisk  : * Running module post-fs-data scripts",
        "11-29 22:47:03.112  1024  1024 I Magisk  : * Running module service scripts",
        "11-29 22:47:03.223  1024  1024 I Magisk  : * boot_complete triggered",
        "11-29 22:47:03.334  1024  1024 I Magisk  : * All done",
    ]

    private let suLog: [(app: String, action: String, time: String)] = [
        ("Termux", "Grant", "22:48:10"),
        ("Aurora Store", "Grant", "22:48:12"),
        ("Shizuku", "Grant", "22:48:15"),
        ("Unknown App", "Deny", "22:48:20"),
        ("MT 管理器", "Grant", "22:48:25"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "日志", trailing: ["square.and.arrow.down"]) { _ in
                showDemoAlert = true
            }
            // 文字页签
            HStack(spacing: 0) {
                ForEach(["Magisk", "超级用户"].indices, id: \.self) { i in
                    Button { tab = i } label: {
                        VStack(spacing: 8) {
                            Text(["Magisk", "超级用户"][i])
                                .font(.system(size: 15, weight: tab == i ? .semibold : .regular))
                                .foregroundStyle(tab == i ? magiskBlue : labelGray)
                            Rectangle()
                                .fill(tab == i ? magiskBlue : Color.clear)
                                .frame(height: 2)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.top, 4)
            Divider()

            ScrollView {
                if tab == 0 {
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(magiskLog, id: \.self) { line in
                            Text(line)
                                .font(.system(size: 11, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(16)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("2026年11月29日")
                            .font(.system(size: 15, weight: .semibold))
                        ForEach(suLog, id: \.time) { e in
                            HStack {
                                Text(e.app)
                                Spacer()
                                Text(e.action)
                                    .foregroundStyle(e.action == "Grant" ? magiskBlue : uninstallRed)
                                Text(e.time)
                                    .foregroundStyle(labelGray)
                                    .font(.system(size: 12))
                            }
                            .font(.system(size: 14))
                            .padding(12)
                            .background(cardGray)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(16)
                }
            }
        }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
    }
}

// MARK: - 模块

struct ModulesView: View {
    @State private var modules: [(name: String, version: String, author: String, desc: String, on: Bool)] = [
        ("Riru", "v26.1.3.r513.8e95115fd4", "Rikka, yujincheng08",
         "Inject into zygote and run codes from \"Riru\" modules in apps or the system server. Support modules using Riru API v24+.", true),
        ("Shamiko", "v1.2.5", "LSPosed Developers",
         "Hide Magisk / root from apps. Works with DenyList disabled.", true),
        ("Play Integrity Fix", "v18.2", "chiteroman",
         "Fix Play Integrity verdicts on devices with custom ROMs.", true),
        ("Zygisk - LSPosed", "v1.10.2", "LSPosed Developers",
         "A Riru / Zygisk module trying to provide an ART hooking framework.", false),
    ]
    @State private var showDemoAlert = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                PageHeader(title: "模块", trailing: ["cylinder.split.1x2"]) { _ in
                    showDemoAlert = true
                }
                ScrollView {
                    VStack(spacing: 14) {
                        Button { showDemoAlert = true } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "shippingbox")
                                Text("从本地安装")
                            }
                            .font(.system(size: 15))
                            .foregroundStyle(magiskBlue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.white)
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(magiskBlue, lineWidth: 1)
                        )

                        Text("当前")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(magiskBlue)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(modules.indices, id: \.self) { i in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(modules[i].name)
                                            .font(.system(size: 16, weight: .semibold))
                                        Text("\(modules[i].version)，作者 \(modules[i].author)")
                                            .font(.system(size: 12))
                                            .foregroundStyle(labelGray)
                                    }
                                    Spacer()
                                    Toggle("", isOn: $modules[i].on)
                                        .labelsHidden()
                                        .tint(magiskBlue)
                                }
                                Text(modules[i].desc)
                                    .font(.system(size: 14))
                                    .foregroundStyle(labelGray)
                                HStack {
                                    Spacer()
                                    Button { showDemoAlert = true } label: {
                                        HStack(spacing: 4) {
                                            Text("移除")
                                            Image(systemName: "trash")
                                        }
                                        .font(.system(size: 14))
                                        .foregroundStyle(labelGray)
                                    }
                                }
                            }
                            .padding(16)
                            .background(cardGray)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 90)
                }
            }
            // 搜索悬浮按钮
            Button { showDemoAlert = true } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(magiskBlue)
                    .frame(width: 56, height: 56)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 3)
            }
            .padding(20)
        }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
    }
}

// MARK: - 设置

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var zygisk = true
    @State private var denylist = false
    @State private var hideApp = false
    @State private var checkUpdate = true

    var body: some View {
        NavigationStack {
            List {
                Section("通用") {
                    row("自定义通道", "稳定版")
                    row("更新通道", "稳定版")
                    Toggle("检查更新", isOn: $checkUpdate)
                }
                Section("Magisk") {
                    Toggle("Zygisk", isOn: $zygisk)
                    Toggle("遵循拒绝列表", isOn: $denylist)
                    row("配置拒绝列表", "")
                }
                Section("应用") {
                    Toggle("隐藏 Magisk 应用", isOn: $hideApp)
                    row("主题", "跟随系统")
                    row("语言", "简体中文")
                }
                Section("关于") {
                    row("版本", "30.7 (30700)")
                    row("开发者", "topjohnwu")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            if !value.isEmpty {
                Text(value).foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
