import AppKit
import CornucopiaCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Cornucopia.Core.Logger(category: "Application")
    private var model: AppModel?
    private var menuBarController: MenuBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        #if DEBUG
        if ProcessInfo.processInfo.environment["NIMBUSPROXY_DARK"] == "1" {
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
        #endif
        let model = AppModel()
        self.model = model
        menuBarController = MenuBarController(model: model)
        let openedBefore = UserDefaults.standard.bool(forKey: "hasShownMappingWindow")
        if ProcessInfo.processInfo.environment["NIMBUSPROXY_OPEN_MAPPINGS"] == "1" || !openedBefore || !model.permissionGranted {
            menuBarController?.showMappings()
            UserDefaults.standard.set(true, forKey: "hasShownMappingWindow")
        }
        logger.info("NimbusProxy menu bar app started")
    }

    func applicationWillTerminate(_ notification: Notification) {
        model?.shutdown()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

@main
enum NimbusProxyApplication {
    @MainActor private static let delegate = AppDelegate()

    @MainActor static func main() {
        let application = NSApplication.shared
        application.delegate = delegate
        application.setActivationPolicy(.accessory)
        application.run()
    }
}
