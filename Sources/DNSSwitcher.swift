// DNS Switcher — a tiny menu-bar app to switch the Mac's DNS servers.
// No network access of its own, no analytics. It only runs Apple's `networksetup` tool.

import SwiftUI
import AppKit
import ServiceManagement

// MARK: - Model

struct DNSProfile: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var servers: [String]          // empty = Automatic (use the router's DNS)

    var isAutomatic: Bool { servers.isEmpty }
    var summary: String { isAutomatic ? "From router / network" : servers.joined(separator: ", ") }
}

extension DNSProfile {
    static let defaults: [DNSProfile] = [
        .init(name: "Automatic", servers: []),
        // Note: Mullvad DNS only answers encrypted (DoH/DoT) queries, so it can't be used here.
        .init(name: "Control D Ad-block", servers: ["76.76.2.2"]),
        .init(name: "AdGuard Ad-block", servers: ["94.140.14.14", "94.140.15.15", "2a10:50c0::ad1:ff", "2a10:50c0::ad2:ff"]),
        .init(name: "Cloudflare", servers: ["1.1.1.1", "1.0.0.1"]),
        .init(name: "Google", servers: ["8.8.8.8", "8.8.4.4"]),
    ]
}

// MARK: - System access (networksetup)

enum NetworkSetup {
    @discardableResult
    static func run(_ path: String, _ args: [String]) -> (code: Int32, out: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        do { try p.run() } catch { return (-1, error.localizedDescription) }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(decoding: data, as: UTF8.self))
    }

    /// The network service ("Wi-Fi", "Ethernet"…) behind the default route.
    static func activeService() -> String {
        let route = run("/sbin/route", ["-n", "get", "default"]).out
        guard let iface = route.split(separator: "\n")
            .first(where: { $0.contains("interface:") })?
            .split(separator: ":").last?.trimmingCharacters(in: .whitespaces)
        else { return "" }

        let order = run("/usr/sbin/networksetup", ["-listnetworkserviceorder"]).out
            .split(separator: "\n").map(String.init)
        for (i, line) in order.enumerated() where line.contains("Device: \(iface))") && i > 0 {
            let nameLine = order[i - 1]
            if let close = nameLine.firstIndex(of: ")") {
                return String(nameLine[nameLine.index(after: close)...]).trimmingCharacters(in: .whitespaces)
            }
        }
        return ""
    }

    static func currentServers(service: String) -> (servers: [String], error: String?) {
        let result = run("/usr/sbin/networksetup", ["-getdnsservers", service])
        let out = result.out
        guard result.code == 0 else { return ([], out.trimmingCharacters(in: .whitespacesAndNewlines)) }
        if out.contains("There aren't any") { return ([], nil) }
        let servers = out.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard servers.allSatisfy(isValidIP) else { return ([], "Could not read DNS settings for this network service.") }
        return (servers, nil)
    }

    static func setServers(_ servers: [String], service: String) -> String? {
        guard !service.isEmpty else { return "No supported active network service found. DNS was not changed." }
        guard servers.allSatisfy(isValidIP) else { return "Enter valid IPv4 or IPv6 addresses. DNS was not changed." }
        let args = ["-setdnsservers", service] + (servers.isEmpty ? ["Empty"] : servers)
        let r = run("/usr/sbin/networksetup", args)
        if r.code == 0 && !r.out.lowercased().contains("error") { return nil }

        // Shell argument quoting and AppleScript string escaping are separate layers.
        let command = "/usr/sbin/networksetup " + args.map(shellQuote).joined(separator: " ")
        let script = "do shell script \(appleScriptLiteral(command)) with administrator privileges"
        let a = run("/usr/bin/osascript", ["-e", script])
        return a.code == 0 ? nil : a.out.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func shellQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\"'\"'") + "'"
    }

    static func appleScriptLiteral(_ value: String) -> String {
        "\"" + value.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r") + "\""
    }

    static func isValidIP(_ s: String) -> Bool {
        var v4 = in_addr(), v6 = in6_addr()
        return inet_pton(AF_INET, s, &v4) == 1 || inet_pton(AF_INET6, s, &v6) == 1
    }
}

// MARK: - App state

@MainActor
final class DNSStore: ObservableObject {
    @Published var profiles: [DNSProfile] { didSet { save() } }
    @Published var service = "Wi-Fi"
    @Published var current: [String] = []
    @Published var lastError: String?

    private let key = "profiles.v1"
    private var timer: Timer?

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([DNSProfile].self, from: data), !saved.isEmpty {
            profiles = saved
        } else {
            profiles = DNSProfile.defaults
        }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(profiles) { UserDefaults.standard.set(data, forKey: key) }
    }

    func refresh() {
        service = NetworkSetup.activeService()
        guard !service.isEmpty else {
            current = []
            lastError = "No supported active network service found. Check your network connection or VPN."
            return
        }
        let result = NetworkSetup.currentServers(service: service)
        current = result.servers
        lastError = result.error

    }

    var activeProfile: DNSProfile? {
        guard !service.isEmpty, lastError == nil else { return nil }
        return profiles.first { Set($0.servers) == Set(current) }
    }

    func apply(_ p: DNSProfile) {
        let error = NetworkSetup.setServers(p.servers, service: service)
        refresh()
        if let error { lastError = error }
    }
}

// MARK: - Menu

struct MenuContent: View {
    @EnvironmentObject var store: DNSStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Text("Network: \(store.service.isEmpty ? "Unavailable" : store.service)")
        Text("Now: \(store.lastError != nil ? "Unavailable" : (store.activeProfile?.name ?? (store.current.isEmpty ? "Automatic" : store.current.joined(separator: ", "))))")
        Divider()
        ForEach(store.profiles) { p in
            Button {
                store.apply(p)
            } label: {
                if store.activeProfile?.id == p.id {
                    Label(p.name, systemImage: "checkmark")
                } else {
                    Text(p.name)
                }
            }
            .disabled(store.service.isEmpty)
        }
        if let err = store.lastError {
            Divider()
            Text("⚠️ \(err)")
        }
        Divider()
        Button("Edit Profiles…") {
            NSApp.activate(ignoringOtherApps: true)
            openWindow(id: "profiles")
        }
        .keyboardShortcut(",")
        Button("Refresh") { store.refresh() }
            .keyboardShortcut("r")
        LaunchAtLoginToggle()
        Divider()
        Button("Quit DNS Switcher") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}

struct LaunchAtLoginToggle: View {
    @State private var enabled = SMAppService.mainApp.status == .enabled
    var body: some View {
        Toggle("Open at Login", isOn: Binding(
            get: { enabled },
            set: { on in
                do {
                    if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                } catch { NSLog("Login item error: \(error)") }
                enabled = SMAppService.mainApp.status == .enabled
            }))
    }
}

// MARK: - Profile editor window

struct ProfilesEditor: View {
    @EnvironmentObject var store: DNSStore
    @State private var selection: DNSProfile.ID?

    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                List(selection: $selection) {
                    ForEach(store.profiles) { p in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.name).fontWeight(store.activeProfile?.id == p.id ? .semibold : .regular)
                            Text(p.summary).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .tag(p.id)
                    }
                    .onMove { store.profiles.move(fromOffsets: $0, toOffset: $1) }
                }
                HStack {
                    Button { addProfile() } label: { Image(systemName: "plus") }
                    Button { deleteSelected() } label: { Image(systemName: "minus") }
                        .disabled(selection == nil)
                    Spacer()
                    Button("Reset to defaults") {
                        store.profiles = DNSProfile.defaults
                        selection = nil
                    }
                }
                .buttonStyle(.borderless)
                .padding(8)
            }
            .frame(minWidth: 220)

            Group {
                if let id = selection, let idx = store.profiles.firstIndex(where: { $0.id == id }) {
                    ProfileForm(profile: $store.profiles[idx]) { store.apply(store.profiles[idx]) }
                        .id(id)
                } else {
                    Text("Select a profile, or press + to add one.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(minWidth: 320)
        }
        .frame(minWidth: 580, minHeight: 340)
    }

    private func addProfile() {
        let p = DNSProfile(name: "New profile", servers: [])
        store.profiles.append(p)
        selection = p.id
    }

    private func deleteSelected() {
        store.profiles.removeAll { $0.id == selection }
        selection = nil
    }
}

struct ProfileForm: View {
    @Binding var profile: DNSProfile
    var onApply: () -> Void
    @State private var serversText = ""

    private var parsed: [String] {
        serversText.split(whereSeparator: { $0 == "," || $0 == " " || $0.isNewline })
            .map(String.init).filter { !$0.isEmpty }
    }
    private var invalid: [String] { parsed.filter { !NetworkSetup.isValidIP($0) } }

    var body: some View {
        Form {
            TextField("Name", text: $profile.name)
            VStack(alignment: .leading, spacing: 4) {
                Text("DNS servers (one per line, IPv4 or IPv6). Leave empty for Automatic.")
                    .font(.caption).foregroundStyle(.secondary)
                TextEditor(text: $serversText)
                    .font(.system(.body, design: .monospaced))
                    .frame(minHeight: 120)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(.quaternary))
                if !invalid.isEmpty {
                    Text("Not a valid IP: \(invalid.joined(separator: ", "))")
                        .font(.caption).foregroundStyle(.red)
                }
            }
            HStack {
                Spacer()
                Button("Use Now", action: onApply)
                    .disabled(!invalid.isEmpty)
            }
        }
        .padding()
        .onAppear { serversText = profile.servers.joined(separator: "\n") }
        .onChange(of: serversText) {
            if invalid.isEmpty { profile.servers = parsed }
        }
    }
}

// MARK: - App

@main
struct DNSSwitcherApp: App {
    @StateObject private var store = DNSStore()

    var body: some Scene {
        MenuBarExtra {
            MenuContent().environmentObject(store)
        } label: {
            let blocking = store.activeProfile?.name.localizedCaseInsensitiveContains("block") ?? false
            Image(systemName: blocking ? "shield.lefthalf.filled" : "network")
        }

        Window("DNS Profiles", id: "profiles") {
            ProfilesEditor().environmentObject(store)
        }
        .windowResizability(.contentSize)
    }
}
