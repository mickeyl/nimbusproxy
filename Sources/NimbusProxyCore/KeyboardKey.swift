import Carbon.HIToolbox
import Foundation

public struct KeyboardKey: Codable, Hashable, Sendable {
    public var keyCode: UInt16
    public var identifier: String

    public init(keyCode: UInt16, identifier: String? = nil) {
        self.keyCode = keyCode
        self.identifier = identifier ?? "keycode-\(keyCode)"
    }

    public var displayTitle: String {
        Self.displayTitlesByKeyCode[keyCode] ?? "Key \(keyCode)"
    }

    public var sortIndex: Int { Int(keyCode) }

    public var defaultRepeats: Bool { true }

    public static let arrowUp = KeyboardKey(keyCode: UInt16(kVK_UpArrow), identifier: "arrow-up")
    public static let arrowRight = KeyboardKey(keyCode: UInt16(kVK_RightArrow), identifier: "arrow-right")
    public static let arrowDown = KeyboardKey(keyCode: UInt16(kVK_DownArrow), identifier: "arrow-down")
    public static let arrowLeft = KeyboardKey(keyCode: UInt16(kVK_LeftArrow), identifier: "arrow-left")
    public static let space = KeyboardKey(keyCode: UInt16(kVK_Space), identifier: "space")
    public static let digit1 = KeyboardKey(keyCode: UInt16(kVK_ANSI_1), identifier: "digit-1")
    public static let digit2 = KeyboardKey(keyCode: UInt16(kVK_ANSI_2), identifier: "digit-2")

    public static let knownKeys: [KeyboardKey] = [
        arrowUp, arrowRight, arrowDown, arrowLeft, space,
        KeyboardKey(keyCode: UInt16(kVK_ANSI_1), identifier: "digit-1"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_2), identifier: "digit-2"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_3), identifier: "digit-3"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_4), identifier: "digit-4"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_5), identifier: "digit-5"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_6), identifier: "digit-6"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_7), identifier: "digit-7"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_8), identifier: "digit-8"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_9), identifier: "digit-9"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_0), identifier: "digit-0"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_A), identifier: "ansi-a"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_B), identifier: "ansi-b"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_C), identifier: "ansi-c"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_D), identifier: "ansi-d"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_E), identifier: "ansi-e"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_F), identifier: "ansi-f"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_G), identifier: "ansi-g"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_H), identifier: "ansi-h"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_I), identifier: "ansi-i"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_J), identifier: "ansi-j"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_K), identifier: "ansi-k"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_L), identifier: "ansi-l"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_M), identifier: "ansi-m"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_N), identifier: "ansi-n"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_O), identifier: "ansi-o"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_P), identifier: "ansi-p"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_Q), identifier: "ansi-q"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_R), identifier: "ansi-r"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_S), identifier: "ansi-s"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_T), identifier: "ansi-t"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_U), identifier: "ansi-u"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_V), identifier: "ansi-v"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_W), identifier: "ansi-w"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_X), identifier: "ansi-x"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_Y), identifier: "ansi-y"),
        KeyboardKey(keyCode: UInt16(kVK_ANSI_Z), identifier: "ansi-z"),
        KeyboardKey(keyCode: UInt16(kVK_Return), identifier: "return"),
        KeyboardKey(keyCode: UInt16(kVK_Tab), identifier: "tab"),
        KeyboardKey(keyCode: UInt16(kVK_Escape), identifier: "escape"),
        KeyboardKey(keyCode: UInt16(kVK_Delete), identifier: "delete"),
        KeyboardKey(keyCode: UInt16(kVK_ForwardDelete), identifier: "forward-delete"),
        KeyboardKey(keyCode: UInt16(kVK_Home), identifier: "home"),
        KeyboardKey(keyCode: UInt16(kVK_End), identifier: "end"),
        KeyboardKey(keyCode: UInt16(kVK_PageUp), identifier: "page-up"),
        KeyboardKey(keyCode: UInt16(kVK_PageDown), identifier: "page-down"),
        KeyboardKey(keyCode: UInt16(kVK_F1), identifier: "f1"),
        KeyboardKey(keyCode: UInt16(kVK_F2), identifier: "f2"),
        KeyboardKey(keyCode: UInt16(kVK_F3), identifier: "f3"),
        KeyboardKey(keyCode: UInt16(kVK_F4), identifier: "f4"),
        KeyboardKey(keyCode: UInt16(kVK_F5), identifier: "f5"),
        KeyboardKey(keyCode: UInt16(kVK_F6), identifier: "f6"),
        KeyboardKey(keyCode: UInt16(kVK_F7), identifier: "f7"),
        KeyboardKey(keyCode: UInt16(kVK_F8), identifier: "f8"),
        KeyboardKey(keyCode: UInt16(kVK_F9), identifier: "f9"),
        KeyboardKey(keyCode: UInt16(kVK_F10), identifier: "f10"),
        KeyboardKey(keyCode: UInt16(kVK_F11), identifier: "f11"),
        KeyboardKey(keyCode: UInt16(kVK_F12), identifier: "f12")
    ].uniquedByKeyCode()

    private static let displayTitlesByKeyCode: [UInt16: String] = [
        UInt16(kVK_UpArrow): "Arrow Up",
        UInt16(kVK_RightArrow): "Arrow Right",
        UInt16(kVK_DownArrow): "Arrow Down",
        UInt16(kVK_LeftArrow): "Arrow Left",
        UInt16(kVK_Space): "Space",
        UInt16(kVK_ANSI_1): "1",
        UInt16(kVK_ANSI_2): "2",
        UInt16(kVK_ANSI_3): "3",
        UInt16(kVK_ANSI_4): "4",
        UInt16(kVK_ANSI_5): "5",
        UInt16(kVK_ANSI_6): "6",
        UInt16(kVK_ANSI_7): "7",
        UInt16(kVK_ANSI_8): "8",
        UInt16(kVK_ANSI_9): "9",
        UInt16(kVK_ANSI_0): "0",
        UInt16(kVK_ANSI_A): "A",
        UInt16(kVK_ANSI_B): "B",
        UInt16(kVK_ANSI_C): "C",
        UInt16(kVK_ANSI_D): "D",
        UInt16(kVK_ANSI_E): "E",
        UInt16(kVK_ANSI_F): "F",
        UInt16(kVK_ANSI_G): "G",
        UInt16(kVK_ANSI_H): "H",
        UInt16(kVK_ANSI_I): "I",
        UInt16(kVK_ANSI_J): "J",
        UInt16(kVK_ANSI_K): "K",
        UInt16(kVK_ANSI_L): "L",
        UInt16(kVK_ANSI_M): "M",
        UInt16(kVK_ANSI_N): "N",
        UInt16(kVK_ANSI_O): "O",
        UInt16(kVK_ANSI_P): "P",
        UInt16(kVK_ANSI_Q): "Q",
        UInt16(kVK_ANSI_R): "R",
        UInt16(kVK_ANSI_S): "S",
        UInt16(kVK_ANSI_T): "T",
        UInt16(kVK_ANSI_U): "U",
        UInt16(kVK_ANSI_V): "V",
        UInt16(kVK_ANSI_W): "W",
        UInt16(kVK_ANSI_X): "X",
        UInt16(kVK_ANSI_Y): "Y",
        UInt16(kVK_ANSI_Z): "Z",
        UInt16(kVK_Return): "Return",
        UInt16(kVK_Tab): "Tab",
        UInt16(kVK_Escape): "Escape",
        UInt16(kVK_Delete): "Delete",
        UInt16(kVK_ForwardDelete): "Forward Delete",
        UInt16(kVK_Home): "Home",
        UInt16(kVK_End): "End",
        UInt16(kVK_PageUp): "Page Up",
        UInt16(kVK_PageDown): "Page Down",
        UInt16(kVK_F1): "F1",
        UInt16(kVK_F2): "F2",
        UInt16(kVK_F3): "F3",
        UInt16(kVK_F4): "F4",
        UInt16(kVK_F5): "F5",
        UInt16(kVK_F6): "F6",
        UInt16(kVK_F7): "F7",
        UInt16(kVK_F8): "F8",
        UInt16(kVK_F9): "F9",
        UInt16(kVK_F10): "F10",
        UInt16(kVK_F11): "F11",
        UInt16(kVK_F12): "F12"
    ]
}

private extension Array where Element == KeyboardKey {
    func uniquedByKeyCode() -> [KeyboardKey] {
        var seen: Set<UInt16> = []
        return filter { seen.insert($0.keyCode).inserted }
    }
}
