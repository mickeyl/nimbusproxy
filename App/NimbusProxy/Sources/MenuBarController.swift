import AppKit
import Combine
import NimbusProxyCore

@MainActor final class MenuBarController: NSObject {
    private let model: AppModel
    private let statusItem: NSStatusItem
    private var stateObserver: AnyCancellable?
    private lazy var windowController = MainWindowController(model: model)

    init(model: AppModel) {
        self.model = model
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()
        configureStatusItem()
        observeState()
        updateStatusIcon()
    }

    func showMappings() {
        windowController.show()
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseDown || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            showMappings()
        }
    }

    @objc private func toggleEnabled() {
        model.setProxyEnabled(!model.isProxyEnabled)
    }

    @objc private func openMappings() {
        showMappings()
    }

    @objc private func toggleLaunchAtLogin() {
        model.setLaunchAtLoginEnabled(!model.launchAtLoginEnabled)
    }

    @objc private func openPermissionSettings() {
        model.requestPermission()
    }

    @objc private func selectProfile(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? UUID else { return }
        model.selectProfile(id)
    }

    @objc private func quit() {
        model.shutdown()
        NSApp.terminate(nil)
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseDown])
    }

    private func showMenu() {
        model.refreshPermission()
        statusItem.menu = makeMenu()
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()

        let status = NSMenuItem(title: statusText, action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)

        let enabled = NSMenuItem(title: R.L.Menu_ENABLED, action: #selector(toggleEnabled), keyEquivalent: "")
        enabled.target = self
        enabled.state = model.isProxyEnabled ? .on : .off
        menu.addItem(enabled)

        menu.addItem(.separator())
        for profile in model.library.profiles {
            let item = NSMenuItem(title: profile.name, action: #selector(selectProfile(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = profile.id
            item.state = profile.id == model.selectedProfileID ? .on : .off
            menu.addItem(item)
        }

        menu.addItem(.separator())
        let mappings = NSMenuItem(title: R.L.Menu_OPEN_MAPPINGS, action: #selector(openMappings), keyEquivalent: "m")
        mappings.target = self
        menu.addItem(mappings)

        let launchAtLogin = NSMenuItem(title: R.L.Menu_LAUNCH_AT_LOGIN, action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchAtLogin.target = self
        launchAtLogin.state = model.launchAtLoginEnabled ? .on : .off
        menu.addItem(launchAtLogin)

        if !model.permissionGranted {
            let permission = NSMenuItem(title: R.L.Menu_PERMISSION, action: #selector(openPermissionSettings), keyEquivalent: "")
            permission.target = self
            menu.addItem(permission)
        }

        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: R.L.Menu_QUIT, action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        return menu
    }

    private func observeState() {
        stateObserver = Publishers.CombineLatest4(
            model.$connectionState,
            model.$isProxyEnabled,
            model.$isRuntimeRunning,
            model.$permissionGranted
        )
        .receive(on: RunLoop.main)
        .sink { [weak self] _ in
            self?.updateStatusIcon()
        }
    }

    private func updateStatusIcon() {
        guard let button = statusItem.button else { return }
        let active = model.isRuntimeRunning
        let connected = model.connectionState != .waiting
        let symbolName = active ? "gamecontroller.fill" : "gamecontroller"
        button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: statusAccessibilityText)
        button.image?.isTemplate = true
        button.attributedTitle = NSAttributedString(
            string: connected ? "•" : "",
            attributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: .bold),
                .baselineOffset: 1
            ]
        )
        button.toolTip = statusAccessibilityText
        button.setAccessibilityLabel(statusAccessibilityText)
    }

    private var statusAccessibilityText: String {
        let connected = model.connectionState != .waiting
        if model.isRuntimeRunning {
            return connected ? R.L.Menu_ICON_ACTIVE_CONNECTED : R.L.Menu_ICON_ACTIVE_WAITING
        }
        return connected ? R.L.Menu_ICON_INACTIVE_CONNECTED : R.L.Menu_ICON_INACTIVE_WAITING
    }

    private var statusText: String {
        guard model.permissionGranted else {
            return R.L.Menu_STATUS_PERMISSION_MISSING
        }
        switch model.connectionState {
            case .waiting:
                return R.L.Menu_STATUS_WAITING
            case .connected(let controller):
                return R.L.Menu_STATUS_CONNECTED(controller.descriptor.displayName)
        }
    }
}
