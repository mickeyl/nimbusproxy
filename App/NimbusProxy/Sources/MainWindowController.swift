import AppKit
import SwiftUI

@MainActor final class MainWindowController: NSWindowController, NSWindowDelegate {
    init(model: AppModel) {
        let contentView = ContentView(model: model)
        let hostingController = NSHostingController(rootView: contentView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = R.L.App_TITLE
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: Metrics.windowMinimumWidth, height: Metrics.windowMinimumHeight)
        window.setContentSize(NSSize(width: Metrics.windowMinimumWidth, height: Metrics.windowMinimumHeight))
        super.init(window: window)
        window.delegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    func show() {
        guard let window else { return }
        NSApp.setActivationPolicy(.accessory)
        if !window.isVisible {
            window.center()
        }
        showWindow(nil)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApplication.shared.activate()
    }
}
