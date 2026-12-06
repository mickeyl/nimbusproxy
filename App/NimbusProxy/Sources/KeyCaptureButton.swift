@preconcurrency import AppKit
import NimbusProxyCore
import SwiftUI

struct KeyCaptureButton: NSViewRepresentable {
    @Binding var key: KeyboardKey

    func makeNSView(context: Context) -> CaptureButton {
        let button = CaptureButton()
        button.bezelStyle = .rounded
        button.controlSize = .regular
        button.onKeyCaptured = { keyCode in
            key = KeyboardKey(keyCode: keyCode)
        }
        button.setButtonType(.momentaryPushIn)
        return button
    }

    func updateNSView(_ nsView: CaptureButton, context: Context) {
        nsView.keyTitle = key.localizedDisplayTitle
        nsView.setAccessibilityLabel(R.L.Main_KEY)
        nsView.needsDisplay = true
    }
}

@MainActor final class CaptureButton: NSButton {
    var keyTitle: String = ""
    var onKeyCaptured: (@MainActor (UInt16) -> Void)?
    private var recording = false

    override nonisolated var acceptsFirstResponder: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        target = self
        action = #selector(beginRecording)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        target = self
        action = #selector(beginRecording)
    }

    override nonisolated func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        MainActor.assumeIsolated {
            updateTitle()
        }
    }

    @objc private func beginRecording() {
        recording = true
        window?.makeFirstResponder(self)
        updateTitle()
    }

    override nonisolated func keyDown(with event: NSEvent) {
        let keyCode = event.keyCode
        let wasRecording = MainActor.assumeIsolated { recording }
        guard wasRecording else {
            super.keyDown(with: event)
            return
        }
        MainActor.assumeIsolated {
            recording = false
            onKeyCaptured?(keyCode)
            updateTitle()
        }
    }

    override nonisolated func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned {
            MainActor.assumeIsolated {
                if recording {
                    recording = false
                    updateTitle()
                }
            }
        }
        return resigned
    }

    private func updateTitle() {
        title = recording ? R.L.Main_CAPTURE_KEY : keyTitle
    }
}
