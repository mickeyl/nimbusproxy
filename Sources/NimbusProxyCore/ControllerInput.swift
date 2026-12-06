import Foundation

public enum ControllerInput: String, CaseIterable, Codable, Hashable, Sendable {
    case dpadUp = "dpad-up"
    case dpadRight = "dpad-right"
    case dpadDown = "dpad-down"
    case dpadLeft = "dpad-left"
    case leftStickUp = "left-stick-up"
    case leftStickRight = "left-stick-right"
    case leftStickDown = "left-stick-down"
    case leftStickLeft = "left-stick-left"
    case a
    case b
    case x
    case y
    case leftShoulder = "left-shoulder"
    case rightShoulder = "right-shoulder"
    case leftTrigger = "left-trigger"
    case rightTrigger = "right-trigger"
    case leftStickClick = "left-stick-click"
    case rightStickClick = "right-stick-click"
    case select
    case start
    case home

    public var direction: Direction? {
        switch self {
            case .dpadUp: return .up
            case .dpadRight: return .right
            case .dpadDown: return .down
            case .dpadLeft: return .left
            default: return nil
        }
    }

    public var logicalButton: LogicalButton? {
        switch self {
            case .a: return .a
            case .b: return .b
            case .x: return .x
            case .y: return .y
            case .leftShoulder: return .leftShoulder
            case .rightShoulder: return .rightShoulder
            case .leftTrigger: return .leftTrigger
            case .rightTrigger: return .rightTrigger
            case .leftStickClick: return .leftStickClick
            case .rightStickClick: return .rightStickClick
            case .select: return .select
            case .start: return .start
            case .home: return .home
            default: return nil
        }
    }

    public var defaultName: String {
        switch self {
            case .dpadUp: return "D-pad Up"
            case .dpadRight: return "D-pad Right"
            case .dpadDown: return "D-pad Down"
            case .dpadLeft: return "D-pad Left"
            case .leftStickUp: return "Left Stick Up"
            case .leftStickRight: return "Left Stick Right"
            case .leftStickDown: return "Left Stick Down"
            case .leftStickLeft: return "Left Stick Left"
            case .a: return "A"
            case .b: return "B"
            case .x: return "X"
            case .y: return "Y"
            case .leftShoulder: return "L1"
            case .rightShoulder: return "R1"
            case .leftTrigger: return "L2"
            case .rightTrigger: return "R2"
            case .leftStickClick: return "L3"
            case .rightStickClick: return "R3"
            case .select: return "Select"
            case .start: return "Start"
            case .home: return "Home"
        }
    }
}
