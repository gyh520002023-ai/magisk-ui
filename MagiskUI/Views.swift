import SwiftUI

// MARK: - 超级用户

struct SuperuserView: View {
    @Binding var tab: Int
    @EnvironmentObject private var toast: ToastCenter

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
    @State private var revokeTarget: SUApp? = nil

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
                                Toggle("", isOn: Binding(
                                    get: { app.on },
                                    set: { newValue in
                                        withAnimation(.easeInOut(duration: 0.2)) { app.on = newValue }
                                        toast.show(newValue ? "已授予 \(app.name) 超级用户权限" : "已拒绝 \(app.name) 的超级用户权限")
                                    }
                                ))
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
                                        .onChange(of: app.notify) { v in
                                            toast.show(v ? "已开启通知" : "已关闭通知")
                                        }
                                }
                                HStack(spacing: 10) {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) { tab = 2 }
                                    } label: {
                                        Text("日志")
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                    }
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(magiskBlue, lineWidth: 1))
                                    .foregroundStyle(magiskBlue)
                                    Button { revokeTarget = app } label: {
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
                        .transition(.move(edge: .leading).combined(with: .opacity))
                    }
                    if apps.isEmpty {
                        Text("没有已授权的应用")
                            .foregroundStyle(labelGray)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .animation(.easeInOut(duration: 0.25), value: apps.count)
            }
        }
        .alert("撤销权限", isPresented: Binding(
            get: { revokeTarget != nil },
            set: { if !$0 { revokeTarget = nil } }
        )) {
            Button("取消", role: .cancel) { revokeTarget = nil }
            Button("撤销", role: .destructive) {
                if let t = revokeTarget {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        apps.removeAll { $0.id == t.id }
                        expanded = nil
                    }
                    toast.show("已撤销 \(t.name) 的权限")
                }
                revokeTarget = nil
            }
        } message: {
            Text("撤销 \(revokeTarget?.name ?? "") 的超级用户权限？")
        }
    }
}

// MARK: - 日志

struct LogView: View {
    @State private var tab = 0
    @State private var openGroups: Set<Int> = [0]
    @State private var cleared = false
    @EnvironmentObject private var toast: ToastCenter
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
            PageHeader(title: "日志", trailing: ["square.and.arrow.down", "trash"]) { i in
                if i == 0 {
                    toast.show("日志已保存到 Download/magisk_log.txt")
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) { cleared = true }
                    toast.show("日志已清空")
                }
            }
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
                if cleared {
                    Text("日志为空")
                        .foregroundStyle(labelGray)
                        .padding(.top, 60)
                        .transition(.opacity)
                } else if tab == 0 {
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
            .animation(.easeInOut(duration: 0.25), value: cleared)
        }
    }
}

// MARK: - 模块

struct ModulesView: View {
    @EnvironmentObject private var toast: ToastCenter

    struct Module: Identifiable {
        let id = UUID()
        var name: String
        var version: String
        var author: String
        var desc: String
        var on: Bool
        var removed: Bool = false
        var updateVersion: String? = nil
    }

    @State private var modules: [Module] = [
        Module(name: "Riru", version: "v26.1.3.r513.8e95115fd4", author: "Rikka, yujincheng08",
               desc: "Inject into zygote and run codes from \"Riru\" modules in apps or the system server. Support modules using Riru API v24+.", on: true),
        Module(name: "Shamiko", version: "v1.2.5", author: "LSPosed Developers",
               desc: "Hide Magisk / root from apps. Works with DenyList disabled.", on: true, updateVersion: "v1.2.6"),
        Module(name: "Play Integrity Fix", version: "v18.2", author: "chiteroman",
               desc: "Fix Play Integrity verdicts on devices with custom ROMs.", on: true),
        Module(name: "Zygisk - LSPosed", version: "v1.10.2", author: "LSPosed Developers",
               desc: "A Riru / Zygisk module trying to provide an ART hooking framework.", on: false),
    ]
    @State private var expanded: UUID? = nil
    @State private var searching = false
    @State private var query = ""
    @State private var showPicker = false
    @State private var installingName: String? = nil
    @State private var updatingName: String? = nil

    private var filtered: [Module] {
        query.isEmpty ? modules : modules.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                PageHeader(title: "模块", trailing: ["cylinder.split.1x2"]) { _ in
                    toast.show("在线仓库已关闭（演示）")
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
                        Button { showPicker = true } label: {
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
                        if filtered.isEmpty {
                            Text("没有找到模块")
                                .foregroundStyle(labelGray)
                                .padding(.top, 30)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 90)
                    .animation(.easeInOut(duration: 0.25), value: modules.count)
                }
            }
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
        .sheet(isPresented: $showPicker) {
            ModulePickerView { file in
                showPicker = false
                installingName = file
            }
        }
        .sheet(item: Binding(
            get: { installingName.map { InstallJob(name: $0) } },
            set: { if $0 == nil { installingName = nil } }
        )) { job in
            ModuleInstallView(fileName: job.name) { doneName in
                withAnimation(.easeInOut(duration: 0.3)) {
                    modules.insert(Module(
                        name: doneName, version: "v1.0.0", author: "benediq",
                        desc: "从本地安装的模块（演示）。", on: true
                    ), at: 0)
                }
                toast.show("模块 \(doneName) 已安装，重启后生效")
            }
        }
        .sheet(item: Binding(
            get: { updatingName.map { InstallJob(name: $0) } },
            set: { if $0 == nil { updatingName = nil } }
        )) { job in
            ModuleInstallView(fileName: job.name + ".zip", isUpdate: true) { _ in
                if let idx = modules.firstIndex(where: { $0.name == job.name }),
                   let v = modules[idx].updateVersion {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        modules[idx].version = v
                        modules[idx].updateVersion = nil
                    }
                    toast.show("\(job.name) 已更新到 \(v)")
                }
            }
        }
    }

    private struct InstallJob: Identifiable {
        let id = UUID()
        let name: String
    }

    private func moduleCard(_ m: Module) -> some View {
        let idx = modules.firstIndex { $0.id == m.id }!
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(m.name)
                            .font(.system(size: 16, weight: .semibold))
                        if m.updateVersion != nil {
                            Text("可更新")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(uninstallRed)
                                .clipShape(Capsule())
                        }
                    }
                    Text("\(m.version)，作者 \(m.author)")
                        .font(.system(size: 12))
                        .foregroundStyle(labelGray)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { modules[idx].on },
                    set: { v in
                        withAnimation(.easeInOut(duration: 0.2)) { modules[idx].on = v }
                        toast.show(v ? "已启用 \(m.name)，重启后生效" : "已禁用 \(m.name)，重启后生效")
                    }
                ))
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
            HStack(spacing: 16) {
                Spacer()
                if m.updateVersion != nil {
                    Button { updatingName = m.name } label: {
                        HStack(spacing: 4) {
                            Text("更新")
                            Image(systemName: "arrow.up.circle")
                        }
                        .font(.system(size: 14))
                        .foregroundStyle(magiskBlue)
                    }
                }
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        modules[idx].removed.toggle()
                    }
                    toast.show(modules[idx].removed ? "\(m.name) 将在下次重启时移除" : "已恢复 \(m.name)")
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
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// 模块文件选择（演示）
struct ModulePickerView: View {
    @Environment(\.dismiss) private var dismiss
    var onPick: (String) -> Void

    private let files = [
        "TrickyStore-v1.3.0.zip",
        "ZygiskNext-1.2.9.zip",
        "PlayIntegrityFix_v19.0.zip",
        "custom-fonts-module.zip",
    ]

    var body: some View {
        NavigationStack {
            List(files, id: \.self) { f in
                Button { onPick(f) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.zipper")
                            .foregroundStyle(magiskBlue)
                        Text(f)
                            .foregroundStyle(.black)
                    }
                }
            }
            .navigationTitle("选择模块文件")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
}

// 模块安装进度（演示）
struct ModuleInstallView: View {
    @Environment(\.dismiss) private var dismiss
    let fileName: String
    var isUpdate = false
    var onDone: (String) -> Void

    @State private var progress = 0.0
    @State private var shownLines = 0
    @State private var finished = false

    private var lines: [String] {
        [
            "- Copying zip to temp directory",
            "- Installing \(fileName)",
            "- Extracting module files",
            "- Running install script",
            "- Setting permissions",
            "- Done",
        ]
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                ProgressView(value: progress)
                    .tint(magiskBlue)
                Text(finished ? (isUpdate ? "更新完成" : "安装完成") : "正在\(isUpdate ? "更新" : "安装")… \(Int(progress * 100))%")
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
                Button {
                    dismiss()
                    if finished { onDone(moduleName) }
                } label: {
                    Text(finished ? "完成" : "请稍候")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(finished ? magiskBlue : Color.gray.opacity(0.3))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(!finished)
            }
            .padding(20)
            .navigationTitle(isUpdate ? "更新模块" : "安装模块")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                withAnimation(.linear(duration: 2.4)) { progress = 1 }
                for i in lines.indices {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.35) {
                        withAnimation(.easeIn(duration: 0.15)) { shownLines = i + 1 }
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation(.easeInOut(duration: 0.2)) { finished = true }
                }
            }
        }
    }

    private var moduleName: String {
        fileName
            .replacingOccurrences(of: ".zip", with: "")
            .components(separatedBy: "-").first ?? fileName
    }
}

// MARK: - 设置

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    @State private var zygisk = true
    @State private var denylist = false
    @State private var checkUpdate = true
    @State private var channel = "稳定版"
    @State private var theme = "跟随系统"
    @State private var language = "简体中文"
    @State private var showHideApp = false

    var body: some View {
        NavigationStack {
            List {
                Section("通用") {
                    NavigationLink {
                        CustomChannelView()
                    } label: {
                        row(icon: "arrow.triangle.branch", color: .blue, "自定义通道", "稳定版")
                    }
                    NavigationLink {
                        PickerView(title: "更新通道", options: ["稳定版", "金丝雀版", "调试版"], selection: $channel)
                    } label: {
                        row(icon: "arrow.up.circle", color: .green, "更新通道", channel)
                    }
                    toggleRow(icon: "bell.badge", color: .orange, "检查更新", $checkUpdate)
                }
                Section("Magisk") {
                    toggleRow(icon: "bolt.fill", color: .purple, "Zygisk", $zygisk)
                    toggleRow(icon: "list.bullet.rectangle", color: .teal, "遵循拒绝列表", $denylist)
                    NavigationLink {
                        DenylistView()
                    } label: {
                        row(icon: "slider.horizontal.3", color: .indigo, "配置拒绝列表", "")
                    }
                }
                Section("应用") {
                    Button { showHideApp = true } label: {
                        row(icon: "eye.slash", color: .gray, "隐藏 Magisk 应用", "")
                    }
                    NavigationLink {
                        PickerView(title: "主题", options: ["跟随系统", "浅色", "深色"], selection: $theme)
                    } label: {
                        row(icon: "paintbrush", color: .pink, "主题", theme)
                    }
                    NavigationLink {
                        PickerView(title: "语言", options: ["简体中文", "English", "日本語"], selection: $language)
                    } label: {
                        row(icon: "globe", color: .cyan, "语言", language)
                    }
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
            .sheet(isPresented: $showHideApp) { HideAppView() }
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
                .foregroundStyle(.black)
            Spacer()
            if !value.isEmpty {
                Text(value).foregroundStyle(.secondary)
            }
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
                .onChange(of: isOn.wrappedValue) { v in
                    toast.show("\(title) 已\(v ? "开启" : "关闭")，重启后生效")
                }
        }
    }
}

// 单选页（更新通道 / 主题 / 语言）
struct PickerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    let title: String
    let options: [String]
    @Binding var selection: String

    var body: some View {
        List(options, id: \.self) { opt in
            Button {
                selection = opt
                toast.show("\(title) 已设为 \(opt)")
                dismiss()
            } label: {
                HStack {
                    Text(opt)
                        .foregroundStyle(.black)
                    Spacer()
                    if selection == opt {
                        Image(systemName: "checkmark")
                            .foregroundStyle(magiskBlue)
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 自定义通道
struct CustomChannelView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    @State private var url = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("输入自定义更新通道的 JSON 地址：")
                .font(.system(size: 14))
                .foregroundStyle(labelGray)
            TextField("https://example.com/channel.json", text: $url)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(cardGray)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            Button {
                toast.show(url.isEmpty ? "已恢复默认通道" : "自定义通道已保存")
                dismiss()
            } label: {
                Text("保存")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(magiskBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .contentShape(RoundedRectangle(cornerRadius: 10))
            }
            Spacer()
        }
        .padding(20)
        .navigationTitle("自定义通道")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 拒绝列表配置
struct DenylistView: View {
    @EnvironmentObject private var toast: ToastCenter

    struct DenyApp: Identifiable {
        let id = UUID()
        var name: String
        var pkg: String
        var on: Bool
    }

    @State private var apps: [DenyApp] = [
        DenyApp(name: "Google Pay", pkg: "com.google.android.apps.walletnfcrel", on: true),
        DenyApp(name: "银行 App", pkg: "com.bank.mobile", on: true),
        DenyApp(name: "游戏 A", pkg: "com.game.a", on: false),
        DenyApp(name: "Netflix", pkg: "com.netflix.mediaclient", on: false),
        DenyApp(name: "支付宝", pkg: "com.eg.android.AlipayGphone", on: true),
    ]
    @State private var query = ""

    private var filtered: [DenyApp] {
        query.isEmpty ? apps : apps.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            ForEach(filtered) { app in
                let idx = apps.firstIndex { $0.id == app.id }!
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name)
                        Text(app.pkg)
                            .font(.system(size: 12))
                            .foregroundStyle(labelGray)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { apps[idx].on },
                        set: { v in
                            apps[idx].on = v
                            toast.show(v ? "已将 \(app.name) 加入拒绝列表" : "已将 \(app.name) 移出拒绝列表")
                        }
                    ))
                    .labelsHidden()
                    .tint(magiskBlue)
                }
            }
        }
        .searchable(text: $query, prompt: "搜索应用")
        .navigationTitle("配置拒绝列表")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 隐藏应用
struct HideAppView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var toast: ToastCenter
    @State private var name = "设置"
    @State private var working = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("将 Magisk 应用伪装成其他应用，输入新名称：")
                    .font(.system(size: 14))
                    .foregroundStyle(labelGray)
                TextField("应用名称", text: $name)
                    .padding(12)
                    .background(cardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                if working {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("正在隐藏…")
                            .foregroundStyle(labelGray)
                    }
                }
                Button {
                    working = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                        toast.show("已隐藏为「\(name)」并创建快捷方式（演示）")
                    }
                } label: {
                    Text("隐藏")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(working || name.isEmpty ? Color.gray.opacity(0.3) : magiskBlue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(working || name.isEmpty)
                Spacer()
            }
            .padding(20)
            .navigationTitle("隐藏 Magisk 应用")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
}
