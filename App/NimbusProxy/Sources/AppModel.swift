import AppKit
import Combine
import CoreGraphics
import Foundation
import NimbusProxyCore
import SwiftUI

@MainActor final class AppModel: ObservableObject {
    @Published private(set) var library: ProfileLibrary
    @Published private(set) var connectionState: ProxyConnectionState = .waiting
    @Published private(set) var permissionGranted = false
    @Published private(set) var isProxyEnabled = true
    @Published private(set) var isRuntimeRunning = false
    @Published var errorMessage: String?

    private enum DefaultsKey {
        static let proxyEnabled = "proxyEnabled"
        static let selectedProfileID = "selectedProfileID"
    }

    private let store = ProfileStore()
    private let engine = ProxyEngine()

    init() {
        let defaultProfile = Self.localizedDefaultProfile()
        do {
            library = try store.loadOrSeed(defaultProfile: defaultProfile)
        } catch {
            _ = try? store.backupCorruptFile()
            library = ProfileLibrary(selectedProfileID: defaultProfile.id, profiles: [defaultProfile])
            try? store.save(library)
            errorMessage = error.localizedDescription
        }
        restoreSelectedProfile()
        isProxyEnabled = UserDefaults.standard.object(forKey: DefaultsKey.proxyEnabled) as? Bool ?? true

        engine.onConnectionState = { [weak self] state in
            self?.connectionState = state
        }
        refreshPermission()
    }

    var selectedProfile: MappingProfile {
        library.selectedProfile ?? Self.localizedDefaultProfile()
    }

    var selectedProfileID: UUID? {
        library.selectedProfile?.id
    }

    func selectedProfileBinding() -> Binding<MappingProfile> {
        Binding(
            get: { self.selectedProfile },
            set: { self.updateProfile($0, restartRuntime: false) }
        )
    }

    func selectedProfileIDBinding() -> Binding<UUID?> {
        Binding(
            get: { self.selectedProfileID },
            set: { id in
                guard let id else { return }
                self.selectProfile(id)
            }
        )
    }

    func updateProfile(_ profile: MappingProfile, restartRuntime shouldRestart: Bool) {
        library.upsert(profile)
        persist()
        if shouldRestart {
            restartRuntime()
        }
    }

    func mappingStructureDidChange() {
        restartRuntime()
    }

    func selectProfile(_ id: UUID) {
        library.select(id)
        persist()
        restartRuntime()
    }

    func addProfile() {
        let profile = MappingProfile(name: R.L.Main_NEW_PROFILE, note: "", mappings: [])
        library.upsert(profile)
        library.select(profile.id)
        persist()
        restartRuntime()
    }

    func duplicateSelectedProfile() {
        let source = selectedProfile
        var copy = source
        copy.id = UUID()
        copy.name = R.L.Main_PROFILE_COPY(source.name)
        copy.mappings = source.mappings.map { mapping in
            var duplicated = mapping
            duplicated.id = UUID()
            return duplicated
        }
        library.upsert(copy)
        library.select(copy.id)
        persist()
        restartRuntime()
    }

    func deleteSelectedProfile() {
        let id = selectedProfile.id
        library.remove(id)
        if library.profiles.isEmpty {
            let replacement = MappingProfile(name: R.L.Main_NEW_PROFILE, mappings: [])
            library.upsert(replacement)
            library.select(replacement.id)
        }
        persist()
        restartRuntime()
    }

    func setProxyEnabled(_ enabled: Bool) {
        isProxyEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: DefaultsKey.proxyEnabled)
        restartRuntime()
    }

    var launchAtLoginEnabled: Bool {
        LaunchAtLogin.isEnabled
    }

    func setLaunchAtLoginEnabled(_ enabled: Bool) {
        LaunchAtLogin.isEnabled = enabled
    }

    func refreshPermission() {
        permissionGranted = CGPreflightPostEventAccess()
        if permissionGranted, isProxyEnabled, !isRuntimeRunning {
            restartRuntime()
        } else if !permissionGranted, isRuntimeRunning {
            engine.stop()
            isRuntimeRunning = false
            connectionState = .waiting
        }
    }

    func requestPermission() {
        _ = CGRequestPostEventAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    func relaunch() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-n", Bundle.main.bundleURL.path]
        do {
            try process.run()
            shutdown()
            NSApp.terminate(nil)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func shutdown() {
        engine.stop()
        isRuntimeRunning = false
    }

    private func restartRuntime() {
        engine.stop()
        isRuntimeRunning = false
        guard isProxyEnabled, permissionGranted else { return }
        do {
            try engine.start(profile: selectedProfile)
            isRuntimeRunning = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func persist() {
        if let id = library.selectedProfile?.id {
            UserDefaults.standard.set(id.uuidString, forKey: DefaultsKey.selectedProfileID)
        } else {
            UserDefaults.standard.removeObject(forKey: DefaultsKey.selectedProfileID)
        }
        do {
            try store.save(library)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func restoreSelectedProfile() {
        let storedID = UserDefaults.standard.string(forKey: DefaultsKey.selectedProfileID).flatMap(UUID.init)
        if let storedID, library.profiles.contains(where: { $0.id == storedID }) {
            library.select(storedID)
        } else {
            library.select(library.profiles.first?.id)
        }
    }

    private static func localizedDefaultProfile() -> MappingProfile {
        var profile = MappingProfile.friendWebGame(
            name: R.L.Default_PROFILE_NAME,
            note: R.L.Default_PROFILE_NOTE
        )
        for index in profile.mappings.indices {
            switch profile.mappings[index].input {
                case .dpadUp, .leftStickUp:
                    profile.mappings[index].name = R.L.Default_MAPPING_MOVE_UP
                case .dpadRight, .leftStickRight:
                    profile.mappings[index].name = R.L.Default_MAPPING_MOVE_RIGHT
                case .dpadDown, .leftStickDown:
                    profile.mappings[index].name = R.L.Default_MAPPING_MOVE_DOWN
                case .dpadLeft, .leftStickLeft:
                    profile.mappings[index].name = R.L.Default_MAPPING_MOVE_LEFT
                case .a:
                    profile.mappings[index].name = R.L.Default_MAPPING_FIRE
                    profile.mappings[index].note = R.L.Default_NOTE_FIRE
                case .x:
                    profile.mappings[index].name = R.L.Default_MAPPING_LIGHT
                    profile.mappings[index].note = R.L.Default_NOTE_LIGHT
                case .y:
                    profile.mappings[index].name = R.L.Default_MAPPING_MARKER
                    profile.mappings[index].note = R.L.Default_NOTE_MARKER
                default:
                    break
            }
        }
        return profile
    }
}
