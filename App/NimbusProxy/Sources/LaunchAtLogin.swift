import CornucopiaCore
import ServiceManagement

enum LaunchAtLogin {
    private static let logger = Cornucopia.Core.Logger(category: "LaunchAtLogin")

    static var isEnabled: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                logger.error("Could not change login item: \(error)")
            }
        }
    }
}
