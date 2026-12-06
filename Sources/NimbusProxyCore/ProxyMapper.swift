import Foundation

public enum KeyTransition: Equatable, Sendable {
    case keyDown(KeyboardKey)
    case keyUp(KeyboardKey)
}

public enum ProxyMapper {
    public static func outputKeys(
        for snapshot: ControllerSnapshot,
        configuration: ProxyConfiguration
    ) -> Set<KeyboardKey> {
        var output: Set<KeyboardKey> = []
        var directions = configuration.movement == .dpad ? snapshot.dpadDirections : []
        if configuration.movement == .both {
            directions.formUnion(snapshot.dpadDirections)
        }

        if configuration.movement == .leftStick || configuration.movement == .both {
            let stick = snapshot.leftStick
            if stick.x <= -configuration.stickDeadzone { directions.insert(.left) }
            if stick.x >= configuration.stickDeadzone { directions.insert(.right) }
            if stick.y >= configuration.stickDeadzone { directions.insert(.up) }
            if stick.y <= -configuration.stickDeadzone { directions.insert(.down) }
        }

        for direction in directions {
            switch direction {
                case .up: output.insert(.arrowUp)
                case .right: output.insert(.arrowRight)
                case .down: output.insert(.arrowDown)
                case .left: output.insert(.arrowLeft)
            }
        }
        if snapshot.pressedButtons.contains(configuration.fireButton) { output.insert(.space) }
        if snapshot.pressedButtons.contains(configuration.lightButton) { output.insert(.digit1) }
        if snapshot.pressedButtons.contains(configuration.markerButton) { output.insert(.digit2) }
        return output
    }

    public static func legacyRepeatDecision(for key: KeyboardKey) -> Bool {
        key != .digit1 && key != .digit2
    }

    public static func transitions(
        from current: Set<KeyboardKey>,
        to target: Set<KeyboardKey>
    ) -> [KeyTransition] {
        let releases = current.subtracting(target).sorted { $0.sortIndex < $1.sortIndex }.map(KeyTransition.keyUp)
        let presses = target.subtracting(current).sorted { $0.sortIndex < $1.sortIndex }.map(KeyTransition.keyDown)
        return releases + presses
    }
}
