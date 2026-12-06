import Foundation

public struct InputMapping: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var input: ControllerInput
    public var key: KeyboardKey
    public var isEnabled: Bool
    public var repeats: Bool
    public var name: String
    public var note: String

    public init(
        id: UUID = UUID(),
        input: ControllerInput,
        key: KeyboardKey,
        isEnabled: Bool = true,
        repeats: Bool? = nil,
        name: String? = nil,
        note: String = ""
    ) {
        self.id = id
        self.input = input
        self.key = key
        self.isEnabled = isEnabled
        self.repeats = repeats ?? key.defaultRepeats
        self.name = name ?? input.defaultName
        self.note = note
    }
}

public struct MappingProfile: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var note: String
    public var mappings: [InputMapping]

    public init(
        id: UUID = UUID(),
        name: String,
        note: String = "",
        mappings: [InputMapping]
    ) {
        self.id = id
        self.name = name
        self.note = note
        self.mappings = mappings
    }

    public func repeatDecision(for key: KeyboardKey) -> Bool? {
        let matching = mappings.filter { $0.isEnabled && $0.key == key }
        guard !matching.isEmpty else { return nil }
        return matching.contains { $0.repeats }
    }
}

public extension MappingProfile {
    static func friendWebGame(name: String = "Friend's Web Game", note: String = "D-pad and left stick move with the arrow keys. A fires with Space, X toggles light with 1, and Y sets a marker with 2.") -> MappingProfile {
        func movement(_ input: ControllerInput, _ key: KeyboardKey, _ name: String) -> InputMapping {
            InputMapping(input: input, key: key, repeats: true, name: name)
        }
        return MappingProfile(
            name: name,
            note: note,
            mappings: [
                movement(.dpadUp, .arrowUp, "Move Up"),
                movement(.dpadRight, .arrowRight, "Move Right"),
                movement(.dpadDown, .arrowDown, "Move Down"),
                movement(.dpadLeft, .arrowLeft, "Move Left"),
                movement(.leftStickUp, .arrowUp, "Move Up"),
                movement(.leftStickRight, .arrowRight, "Move Right"),
                movement(.leftStickDown, .arrowDown, "Move Down"),
                movement(.leftStickLeft, .arrowLeft, "Move Left"),
                InputMapping(input: .a, key: .space, repeats: true, name: "Fire", note: "Keyboard Space"),
                InputMapping(input: .x, key: .digit1, repeats: false, name: "Light", note: "Keyboard 1; repeat is off so the light does not flap"),
                InputMapping(input: .y, key: .digit2, repeats: false, name: "Marker", note: "Keyboard 2; repeat is off so one press sets one marker")
            ]
        )
    }
}
