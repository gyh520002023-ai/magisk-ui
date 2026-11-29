import SwiftUI

// MARK: - 超级用户

struct SuperuserView: View {
    struct SUApp: Identifiable {
        let id = UUID()
        var name: String
        var pkg: String
        var color: Color
        var on: Bool
        var notify: Bool = true
    }

    @State private var apps: [SUApp] = [
        SUApp(name: "[SharedUser] Termux user", pkg: "com.termux:10200", color: .black, on: true),
        SUApp(name: "Aurora Store", pkg: "com.aurora.store", color: .purple, on: true),
        SUApp(name: "Shizuku", pkg: "moe.shizuku.privileged.api", color: .blue, on: true),
        SUApp(name: "MT 管理器", pkg: "bin.mt.plus", color: .orange, on: true),
        SUApp(name: "Scene5", pkg: "com.omarea.vtools", color: .teal, on: false),
        SUApp(name: "Icebox", pkg: "com.catchingnow.icebox", color: .indigo, on: false),
    ]
    @State private var expanded: UUID? = nil
    @State private var showDemoAlert = false

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "超级用户")
            ScrollView {
                VStack(spacing: 12) {
                    ForEach($apps) { $app in
                        VStack(spacing: 0) {
                            HStack(spacing: 14) {
                                Circle()
                                    .fill(app.color)
                                    .frame(width: 46, height: 46)
                                    .overlay(
                                        Text(String(app.name.prefix(1)))
                                            .foregroundStyle(.white)
                                            .font(.system(size: 19, weight: .semibold))
                                    )
                                    .opacity(app.on ? 1 : 0.45)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(app.name)
                                        .font(.system(size: 16, weight: .medium))
                                        .opacity(app.on ? 1 : 0.55)
                                    Text(app.pkg)
                                        .font(.system(size: 12))
                                        .foregroundStyle(labelGray)
                                }
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(labelGray)
                                    .rotationEffect(.degrees(expanded == app.id ? 180 : 0))
                                Toggle("", isOn: $app.on.animation(.easeInOut(duration: 0.2)))
                                    .labelsHidden()
                                    .tint(magiskBlue)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    expanded = expanded == app.id ? nil : app.id
                                }
                            }

                            if expanded == app.id {
                                Divider().padding(.vertical, 10)
                                HStack {
                                    Text("通知")
                                        .font(.system(size: 14))
                                    Spacer()
                                    Toggle("", isOn: $app.notify)
                                        .labelsHidden()
                                        .tint(magiskBlue)
                                }
                                HStack(spacing: 10) {
                                    Button { showDemoAlert = true } label: {
                                        Text("日志")
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                    }
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(magiskBlue, lineWidth: 1))
                                    .foregroundStyle(magiskBlue)
                                    Button { showDemoAlert = true } label: {
                                        Text("撤销")
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                    }
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(uninstallRed, lineWidth: 1))
                                    .foregroundStyle(uninstallRed)
                                }
                                .font(.system(size: 14))
                                .padding(.top, 10)
                            }
                        }
                        .padding(16)
                        .background(cardGray)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
    }
}

// MARK: - 日志

struct LogView: View {
    @State private var tab = 0
    @State private var showDemoAlert = false
    @State private var openGroups: Set<Int> = [0]
    @Namespace private var tabNS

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

    private let suGroups: [(date: String, entries: [(app: String, action: String, time: String)])] = [
        ("2026年11月29日", [
            ("Termux", "Grant", "22:48:10"),
            ("Aurora Store", "Grant", "22:48:12"),
            ("Shizuku", "Grant", "22:48:15"),
            ("Unknown App", "Deny", "22:48:20"),
            ("MT 管理器", "Grant", "22:48:25"),
        ]),
        ("2026年11月28日", [
            ("Termux", "Grant", "09:12:03"),
            ("Scene5", "Deny", "09:15:44"),
            ("Shizuku", "Grant", "21:03:17"),
        ]),
        ("2026年11月27日", [
            ("Aurora Store", "Grant", "18:40:52"),
        ]),
    ]

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(title: "日志", trailing: ["square.and.arrow.down"]) { _ in
                showDemoAlert = true
            }
            // 文字页签（下划线滑动动画）
            HStack(spacing: 0) {
                ForEach(["Magisk", "超级用户"].indices, id: \.self) { i in
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) { tab = i }
                    } label: {
                        VStack(spacing: 8) {
                            Text(["Magisk", "超级用户"][i])
                                .font(.system(size: 15, weight: tab == i ? .semibold : .regular))
                                .foregroundStyle(tab == i ? magiskBlue : labelGray)
                            ZStack {
                                Rectangle().fill(Color.clear).frame(height: 2)
                                if tab == i {
                                    Rectangle()
                                        .fill(magiskBlue)
                                        .frame(height: 2)
                                        .matchedGeometryEffect(id: "logtab", in: tabNS)
                                }
                            }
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
                    .transition(.opacity)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(suGroups.indices, id: \.self) { g in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(suGroups[g].date)
                                        .font(.system(size: 15, weight: .semibold))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(labelGray)
                                        .rotationEffect(.degrees(openGroups.contains(g) ? 180 : 0))
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        if openGroups.contains(g) { openGroups.remove(g) } else { openGroups.insert(g) }
                                    }
                                }
                                if openGroups.contains(g) {
                                    ForEach(suGroups[g].entries, id: \.time) { e in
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
                            }
                        }
                    }
                    .padding(16)
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: tab)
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
    struct Module: Identifiable {
        let id = UUID()
        var name: String
        var version: String
        var author: String
        var desc: String
        var on: Bool
        var removed: Bool = false
    }

    @State private var modules: [Module] = [
        Module(name: "Riru", version: "v26.1.3.r513.8e95115fd4", author: "Rikka, yujincheng08",
               desc: "Inject into zygote and run codes from \"Riru\" modules in apps or the system server. Support modules using Riru API v24+.", on: true),
        Module(name: "Shamiko", version: "v1.2.5", author: "LSPosed Developers",
               desc: "Hide Magisk / root from apps. Works with DenyList disabled.", on: true),
        Module(name: "Play Integrity Fix", version: "v18.2", author: "chiteroman",
               desc: "Fix Play Integrity verdicts on devices with custom ROMs.", on: true),
        Module(name: "Zygisk - LSPosed", version: "v1.10.2", author: "LSPosed Developers",
               desc: "A Riru / Zygisk module trying to provide an ART hooking framework.", on: false),
    ]
    @State private var expanded: UUID? = nil
    @State private var searching = false
    @State private var query = ""
    @State private var showDemoAlert = false

    private var filtered: [Module] {
        query.isEmpty ? modules : modules.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                PageHeader(title: "模块", trailing: ["cylinder.split.1x2"]) { _ in
                    showDemoAlert = true
                }
                if searching {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(labelGray)
                        TextField("搜索模块", text: $query)
                            .font(.system(size: 15))
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                searching = false
                                query = ""
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(labelGray)
                        }
                    }
                    .padding(10)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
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

                        ForEach(filtered) { m in
                            moduleCard(m)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 90)
                }
            }
            // 搜索悬浮按钮
            if !searching {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { searching = true }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(magiskBlue)
                        .frame(width: 56, height: 56)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.18), radius: 6, y: 3)
                }
                .padding(20)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .alert("演示 UI", isPresented: $showDemoAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("这是仿 Magisk 界面的演示，没有实际功能。")
        }
    }

    private func moduleCard(_ m: Module) -> some View {
        let idx = modules.firstIndex { $0.id == m.id }!
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(m.name)
                        .font(.system(size: 16, weight: .semibold))
                    Text("\(m.version)，作者 \(m.author)")
                        .font(.system(size: 12))
                        .foregroundStyle(labelGray)
                }
                Spacer()
                Toggle("", isOn: $modules[idx].on.animation(.easeInOut(duration: 0.2)))
                    .labelsHidden()
                    .tint(magiskBlue)
            }
            if m.removed {
                Text("模块将在下次重启时移除")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(uninstallRed)
            } else if !m.on {
                Text("模块已禁用")
                    .font(.system(size: 13))
                    .foregroundStyle(labelGray)
            }
            if expanded == m.id {
                Text(m.desc)
                    .font(.system(size: 14))
                    .foregroundStyle(labelGray)
                    .transition(.opacity)
            }
            HStack {
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        modules[idx].removed.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(m.removed ? "恢复" : "移除")
                        Image(systemName: m.removed ? "arrow.uturn.backward" : "trash")
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(m.removed ? magiskBlue : labelGray)
                }
            }
        }
        .padding(16)
        .background(cardGray)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .opacity(m.on || m.removed ? 1 : 0.6)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.25)) {
                expanded = expanded == m.id ? nil : m.id
            }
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
                    row(icon: "arrow.triangle.branch", color: .blue, "自定义通道", "稳定版")
                    row(icon: "arrow.up.circle", color: .green, "更新通道", "稳定版")
                    toggleRow(icon: "bell.badge", color: .orange, "检查更新", $checkUpdate)
                }
                Section("Magisk") {
                    toggleRow(icon: "bolt.fill", color: .purple, "Zygisk", $zygisk)
                    toggleRow(icon: "list.bullet.rectangle", color: .teal, "遵循拒绝列表", $denylist)
                    row(icon: "slider.horizontal.3", color: .indigo, "配置拒绝列表", "")
                }
                Section("应用") {
                    toggleRow(icon: "eye.slash", color: .gray, "隐藏 Magisk 应用", $hideApp)
                    row(icon: "paintbrush", color: .pink, "主题", "跟随系统")
                    row(icon: "globe", color: .cyan, "语言", "简体中文")
                }
                Section("关于") {
                    row(icon: "info.circle", color: .blue, "版本", "30.7 (30700)")
                    row(icon: "person", color: .brown, "开发者", "topjohnwu")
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

    private func iconBadge(_ icon: String, _ color: Color) -> some View {
        Image(systemName: icon)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    private func row(icon: String, color: Color, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            iconBadge(icon, color)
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

    private func toggleRow(icon: String, color: Color, _ title: String, _ isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            iconBadge(icon, color)
            Text(title)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(magiskBlue)
        }
    }
}
