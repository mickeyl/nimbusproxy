import CoreGraphics
import Foundation

public enum KeyboardEmission: Equatable, Sendable {
    case keyDown(KeyboardKey, repeated: Bool)
    case keyUp(KeyboardKey)
}

public final class KeyboardEmitter {
    public var onEmission: ((KeyboardEmission) -> Void)?
    public var repeatDecision: ((KeyboardKey) -> Bool)?

    private let dryRun: Bool
    private let repeatEnabled: Bool
    private let repeatInterval: TimeInterval
    private let repeatDelay: TimeInterval
    private let eventSource = CGEventSource(stateID: .hidSystemState)

    private var heldKeys: Set<KeyboardKey> = []
    private var pressDates: [KeyboardKey: Date] = [:]
    private var repeatTimer: Timer?

    public init(
        dryRun: Bool,
        repeatEnabled: Bool,
        repeatHz: Double,
        repeatDelay: TimeInterval
    ) {
        self.dryRun = dryRun
        self.repeatEnabled = repeatEnabled
        self.repeatInterval = 1 / repeatHz
        self.repeatDelay = repeatDelay
    }

    public func apply(_ transitions: [KeyTransition]) {
        for transition in transitions {
            switch transition {
                case .keyDown(let key):
                    press(key)
                case .keyUp(let key):
                    release(key)
            }
        }
    }

    public func releaseAll() {
        for key in heldKeys.sorted(by: { $0.sortIndex < $1.sortIndex }) {
            release(key)
        }
    }

    private func press(_ key: KeyboardKey) {
        guard !heldKeys.contains(key) else { return }
        heldKeys.insert(key)
        pressDates[key] = Date()
        emit(key, keyDown: true, repeated: false)
        guard repeatEnabled, shouldRepeat(key) else { return }
        ensureRepeatTimer()
    }

    private func release(_ key: KeyboardKey) {
        guard heldKeys.contains(key) else { return }
        heldKeys.remove(key)
        pressDates.removeValue(forKey: key)
        emit(key, keyDown: false, repeated: false)
        if !heldKeys.contains(where: shouldRepeat) {
            stopRepeatTimer()
        }
    }

    private func shouldRepeat(_ key: KeyboardKey) -> Bool {
        repeatDecision?(key) ?? key.defaultRepeats
    }

    private func emit(_ key: KeyboardKey, keyDown: Bool, repeated: Bool) {
        let emission: KeyboardEmission = keyDown ? .keyDown(key, repeated: repeated) : .keyUp(key)
        onEmission?(emission)
        guard !dryRun else { return }
        guard let event = CGEvent(keyboardEventSource: eventSource, virtualKey: key.keyCode, keyDown: keyDown) else { return }
        event.flags = []
        if repeated {
            event.setIntegerValueField(.keyboardEventAutorepeat, value: 1)
        }
        event.post(tap: .cghidEventTap)
    }

    private func ensureRepeatTimer() {
        guard repeatTimer == nil else { return }
        let target = WeakKeyboardRepeatTarget(owner: self)
        let timer = Timer(
            timeInterval: repeatInterval,
            target: target,
            selector: #selector(WeakKeyboardRepeatTarget.fire(_:)),
            userInfo: nil,
            repeats: true
        )
        repeatTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopRepeatTimer() {
        repeatTimer?.invalidate()
        repeatTimer = nil
    }

    fileprivate func repeatTick() {
        let now = Date()
        let dueKeys = heldKeys
            .filter { key in
                guard shouldRepeat(key), let pressDate = pressDates[key] else { return false }
                return now.timeIntervalSince(pressDate) >= repeatDelay
            }
            .sorted { $0.sortIndex < $1.sortIndex }
        for key in dueKeys {
            emit(key, keyDown: true, repeated: true)
        }
    }
}

private final class WeakKeyboardRepeatTarget: NSObject {
    weak var owner: KeyboardEmitter?

    init(owner: KeyboardEmitter) {
        self.owner = owner
    }

    @objc func fire(_ timer: Timer) {
        owner?.repeatTick()
    }
}
