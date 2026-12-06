import Foundation

public enum ProfileMapper {
    public static func activeInputs(
        for snapshot: ControllerSnapshot,
        configuration: ProxyConfiguration
    ) -> Set<ControllerInput> {
        var inputs: Set<ControllerInput> = []
        if configuration.movement != .leftStick {
            for direction in snapshot.dpadDirections {
                switch direction {
                    case .up: inputs.insert(.dpadUp)
                    case .right: inputs.insert(.dpadRight)
                    case .down: inputs.insert(.dpadDown)
                    case .left: inputs.insert(.dpadLeft)
                }
            }
        }

        if configuration.movement != .dpad {
            let stick = snapshot.leftStick
            if stick.x <= -configuration.stickDeadzone { inputs.insert(.leftStickLeft) }
            if stick.x >= configuration.stickDeadzone { inputs.insert(.leftStickRight) }
            if stick.y >= configuration.stickDeadzone { inputs.insert(.leftStickUp) }
            if stick.y <= -configuration.stickDeadzone { inputs.insert(.leftStickDown) }
        }

        for button in snapshot.pressedButtons {
            switch button {
                case .a: inputs.insert(.a)
                case .b: inputs.insert(.b)
                case .x: inputs.insert(.x)
                case .y: inputs.insert(.y)
                case .leftShoulder: inputs.insert(.leftShoulder)
                case .rightShoulder: inputs.insert(.rightShoulder)
                case .leftTrigger: inputs.insert(.leftTrigger)
                case .rightTrigger: inputs.insert(.rightTrigger)
                case .leftStickClick: inputs.insert(.leftStickClick)
                case .rightStickClick: inputs.insert(.rightStickClick)
                case .select: inputs.insert(.select)
                case .start: inputs.insert(.start)
                case .home: inputs.insert(.home)
            }
        }
        return inputs
    }

    public static func outputKeys(
        for snapshot: ControllerSnapshot,
        profile: MappingProfile,
        configuration: ProxyConfiguration
    ) -> Set<KeyboardKey> {
        let inputs = activeInputs(for: snapshot, configuration: configuration)
        return Set(profile.mappings.compactMap { mapping in
            guard mapping.isEnabled, inputs.contains(mapping.input) else { return nil }
            return mapping.key
        })
    }
}
