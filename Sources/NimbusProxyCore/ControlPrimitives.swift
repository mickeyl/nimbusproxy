import Foundation

public enum ControllerModel: String, Codable, Sendable {
    case original
    case plus

    public var displayName: String {
        switch self {
            case .original: return "SteelSeries Nimbus"
            case .plus: return "SteelSeries Nimbus+"
        }
    }

    public var expectedReportLength: Int {
        switch self {
            case .original: return 17
            case .plus: return 8
        }
    }
}

public enum LogicalButton: String, CaseIterable, Codable, Hashable, Sendable {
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

    public var displayName: String {
        switch self {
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

public enum Direction: String, CaseIterable, Codable, Hashable, Sendable {
    case up
    case right
    case down
    case left
}

public enum MovementSource: String, CaseIterable, Codable, Sendable {
    case dpad
    case leftStick = "left-stick"
    case both
}

public enum DpadMode: String, CaseIterable, Codable, Sendable {
    case strongest
    case independent
}

public struct StickAxes: Equatable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double = 0, y: Double = 0) {
        self.x = x
        self.y = y
    }
}

public struct ControllerSnapshot: Equatable, Sendable {
    public var dpadDirections: Set<Direction>
    public var pressedButtons: Set<LogicalButton>
    public var leftStick: StickAxes
    public var rightStick: StickAxes

    public init(
        dpadDirections: Set<Direction> = [],
        pressedButtons: Set<LogicalButton> = [],
        leftStick: StickAxes = StickAxes(),
        rightStick: StickAxes = StickAxes()
    ) {
        self.dpadDirections = dpadDirections
        self.pressedButtons = pressedButtons
        self.leftStick = leftStick
        self.rightStick = rightStick
    }
}

public struct ProxyConfiguration: Equatable, Sendable {
    public var movement: MovementSource
    public var dpadMode: DpadMode
    public var stickDeadzone: Double
    public var dpadThreshold: Double
    public var buttonThreshold: Double
    public var fireButton: LogicalButton
    public var lightButton: LogicalButton
    public var markerButton: LogicalButton
    public var repeatEnabled: Bool
    public var repeatHz: Double
    public var repeatDelay: Double

    public init(
        movement: MovementSource = .both,
        dpadMode: DpadMode = .strongest,
        stickDeadzone: Double = 0.35,
        dpadThreshold: Double = 0.08,
        buttonThreshold: Double = 0.20,
        fireButton: LogicalButton = .a,
        lightButton: LogicalButton = .x,
        markerButton: LogicalButton = .y,
        repeatEnabled: Bool = true,
        repeatHz: Double = 20,
        repeatDelay: Double = 0.35
    ) {
        self.movement = movement
        self.dpadMode = dpadMode
        self.stickDeadzone = stickDeadzone
        self.dpadThreshold = dpadThreshold
        self.buttonThreshold = buttonThreshold
        self.fireButton = fireButton
        self.lightButton = lightButton
        self.markerButton = markerButton
        self.repeatEnabled = repeatEnabled
        self.repeatHz = repeatHz
        self.repeatDelay = repeatDelay
    }

    public func validate() throws {
        guard (0..<1).contains(stickDeadzone) else {
            throw ConfigurationError.invalidValue("stick-deadzone", "must be at least 0 and less than 1")
        }
        guard (0...1).contains(dpadThreshold) else {
            throw ConfigurationError.invalidValue("dpad-threshold", "must be between 0 and 1")
        }
        guard (0...1).contains(buttonThreshold) else {
            throw ConfigurationError.invalidValue("button-threshold", "must be between 0 and 1")
        }
        guard (1...100).contains(repeatHz) else {
            throw ConfigurationError.invalidValue("repeat-hz", "must be between 1 and 100")
        }
        guard (0...5).contains(repeatDelay) else {
            throw ConfigurationError.invalidValue("repeat-delay", "must be between 0 and 5 seconds")
        }
    }
}

public enum ConfigurationError: Error, Equatable, LocalizedError {
    case invalidValue(String, String)

    public var errorDescription: String? {
        switch self {
            case .invalidValue(let option, let requirement):
                return "Invalid value for --\(option): \(requirement)."
        }
    }
}
