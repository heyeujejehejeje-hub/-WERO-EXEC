import SwiftUI

private enum WEROTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case editor = "Editor"
    case library = "Library"
    case console = "Console"
    case settings = "Settings"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .home: "square.grid.2x2.fill"
        case .editor: "chevron.left.forwardslash.chevron.right"
        case .library: "folder.fill"
        case .console: "terminal.fill"
        case .settings: "slider.horizontal.3"
        }
    }
}

struct RootView: View {
    @Environment(WEROAppModel.self) private var model
    @State private var tab: WEROTab = .home

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case .home: home
                    case .editor: EditorView()
                    case .library: LibraryView()
                    case .console: ConsoleView()
                    case .settings: SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                tabBar
            }
        }
        .tint(Color(red: 0.45, green: 0.42, blue: 1))
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "bolt.fill").font(.system(size: 19, weight: .black)).foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text("WERO").font(.system(size: 19, weight: .black, design: .rounded)).tracking(2)
                Text("EXEC  •  LUАU LAB").font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1.8).foregroundStyle(.secondary)
            }
            Spacer()
            Circle().fill(Color.green).frame(width: 7, height: 7)
            Text("READY").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1).foregroundStyle(.green)
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 18)
    }

    private var home: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 9) {
                    Text("YOUR WORKSPACE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(.purple.opacity(0.9))
                    Text("Build something\n**brilliant.**")
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("A clean space for your Luau ideas.")
                        .font(.system(size: 14)).foregroundStyle(.white.opacity(0.55))
                }
                HStack(spacing: 12) {
                    statCard("SCRIPTS", value: "\(model.scripts.count)", icon: "doc.text.fill")
                    statCard("FAVORITES", value: "\(model.scripts.filter(\.isFavorite).count)", icon: "star.fill")
                }
                Button { model.addScript(); tab = .editor } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill").font(.title3)
                        Text("Create new script").font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Image(systemName: "arrow.up.right").font(.caption.bold())
                    }
                    .padding(18).background(LinearGradient(colors: [.purple.opacity(0.85), .blue.opacity(0.75)], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }.buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("RECENT SCRIPTS", action: "View all") { tab = .library }
                    ForEach(model.scripts.prefix(3)) { script in
                        Button { model.selectedScriptID = script.id; tab = .editor } label: {
                            HStack(spacing: 13) {
                                Image(systemName: "doc.text").foregroundStyle(.purple).frame(width: 40, height: 40).background(.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 12))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(script.title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                                    Text("Luau source").font(.system(size: 11)).foregroundStyle(.white.opacity(0.4))
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.3))
                            }.padding(13).background(.white.opacity(0.045)).clipShape(RoundedRectangle(cornerRadius: 15))
                        }.buttonStyle(.plain)
                    }
                }
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "shield.lefthalf.filled").foregroundStyle(.cyan)
                    Text("WERO is a standalone editor and learning lab. It does not connect to or modify Roblox.")
                        .font(.system(size: 11)).foregroundStyle(.white.opacity(0.5))
                }.padding(14).background(.cyan.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 14))
            }.padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    private func statCard(_ title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).foregroundStyle(.purple).font(.system(size: 15))
            Text(value).font(.system(size: 25, weight: .bold, design: .rounded))
            Text(title).font(.system(size: 9, weight: .bold)).tracking(1.3).foregroundStyle(.white.opacity(0.45))
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func sectionTitle(_ title: String, action: String, onTap: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.55))
            Spacer()
            Button(action, action: onTap).font(.system(size: 11, weight: .semibold))
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(WEROTab.allCases) { item in
                Button { tab = item } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.symbol).font(.system(size: 16, weight: .semibold))
                        Text(item.rawValue).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(tab == item ? .white : .white.opacity(0.38))
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(tab == item ? .purple.opacity(0.2) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(.plain)
            }
        }.padding(8).background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 20)).padding(.horizontal, 14).padding(.bottom, 8)
    }
}

private struct EditorView: View {
    @Environment(WEROAppModel.self) private var model
    @State private var code = ""
    @State private var loadedID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                pageHeading("Code editor", subtitle: "Write and organize your Luau")
                Spacer()
                Button { model.addScript(); loadSelected() } label: { Image(systemName: "plus").font(.headline).padding(11).background(.purple.opacity(0.2)).clipShape(Circle()) }
            }
            if let script = model.selectedScript {
                HStack {
                    Image(systemName: "doc.text").foregroundStyle(.purple)
                    Text(script.title).font(.system(size: 12, weight: .semibold))
                    Spacer()
                    Text("LUAU").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(.secondary)
                }.padding(12).background(.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 12))
                TextEditor(text: $code)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .scrollContentBackground(.hidden).padding(8)
                    .background(Color.black.opacity(0.28)).clipShape(RoundedRectangle(cornerRadius: 15))
                    .onChange(of: code) { _, newValue in model.updateCode(newValue, for: script.id) }
                    .onAppear { loadSelected() }
                    .onChange(of: script.id) { _, _ in loadSelected() }
                Text("Local editing only • No Roblox injection").font(.system(size: 10)).foregroundStyle(.white.opacity(0.35))
            } else { ContentUnavailableView("No script selected", systemImage: "doc.text") }
        }.padding(20)
    }

    private func loadSelected() {
        guard let script = model.selectedScript else { return }
        loadedID = script.id
        code = script.code
    }
}

private struct LibraryView: View {
    @Environment(WEROAppModel.self) private var model
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                pageHeading("My scripts", subtitle: "Your local Luau collection")
                Spacer()
                Button { model.addScript() } label: { Image(systemName: "plus").padding(11).background(.purple.opacity(0.2)).clipShape(Circle()) }
            }
            List {
                ForEach(model.scripts) { script in
                    HStack {
                        Image(systemName: "doc.text.fill").foregroundStyle(.purple)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(script.title).font(.system(size: 14, weight: .semibold))
                            Text("Updated \(script.updatedAt.formatted(date: .abbreviated, time: .shortened))").font(.system(size: 10)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { toggleFavorite(script) } label: { Image(systemName: script.isFavorite ? "star.fill" : "star").foregroundStyle(.yellow) }.buttonStyle(.plain)
                    }.listRowBackground(Color.white.opacity(0.045))
                }.onDelete { model.scripts.remove(atOffsets: $0) }
            }.scrollContentBackground(.hidden).listStyle(.plain)
        }.padding(20)
    }
    private func toggleFavorite(_ script: WEROScript) {
        guard let i = model.scripts.firstIndex(of: script) else { return }
        model.scripts[i].isFavorite.toggle()
    }
}

private struct ConsoleView: View {
    @Environment(WEROAppModel.self) private var model
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            pageHeading("Console", subtitle: "Workspace activity and output")
            VStack(alignment: .leading, spacing: 10) {
                HStack { Circle().fill(.red).frame(width: 7, height: 7); Circle().fill(.yellow).frame(width: 7, height: 7); Circle().fill(.green).frame(width: 7, height: 7); Spacer(); Text("WERO TERMINAL").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1).foregroundStyle(.secondary) }
                ForEach(Array(model.consoleLines.enumerated()), id: \.offset) { _, line in
                    Text("> \(line)").font(.system(size: 12, design: .monospaced)).foregroundStyle(.green.opacity(0.85))
                }
                Spacer()
            }.padding(16).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(.black.opacity(0.35)).clipShape(RoundedRectangle(cornerRadius: 16))
            Button("Clear console") { model.consoleLines = [] }.font(.system(size: 12, weight: .semibold))
        }.padding(20)
    }
}

private struct SettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            pageHeading("Settings", subtitle: "Your WERO workspace")
            settingsRow("Appearance", detail: "Dark interface", icon: "moon.fill")
            settingsRow("Privacy", detail: "Scripts stay on this device in this starter build", icon: "lock.fill")
            settingsRow("About WERO EXEC", detail: "Version 1.0 • Luau editor", icon: "bolt.fill")
            Spacer()
            Text("WERO EXEC is not affiliated with Roblox Corporation.")
                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.35))
        }.padding(20)
    }
    private func settingsRow(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon).foregroundStyle(.purple).frame(width: 38, height: 38).background(.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 4) { Text(title).font(.system(size: 13, weight: .semibold)); Text(detail).font(.system(size: 10)).foregroundStyle(.secondary) }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }.padding(13).background(.white.opacity(0.045)).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private func pageHeading(_ title: String, subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 5) {
        Text(title).font(.system(size: 25, weight: .bold, design: .rounded))
        Text(subtitle).font(.system(size: 12)).foregroundStyle(.white.opacity(0.45))
    }
}
