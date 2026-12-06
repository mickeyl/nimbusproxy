import ArgumentParser
import NimbusProxyCore

struct LogicalButtonArgument: ExpressibleByArgument {
    var value: LogicalButton

    init(_ value: LogicalButton) {
        self.value = value
    }

    init?(argument: String) {
        guard let value = LogicalButton(rawValue: argument) else { return nil }
        self.value = value
    }

    var defaultValueDescription: String {
        value.rawValue
    }

    static var allValueStrings: [String] {
        LogicalButton.allCases.map(\.rawValue)
    }
}

struct MovementSourceArgument: ExpressibleByArgument {
    var value: MovementSource

    init(_ value: MovementSource) {
        self.value = value
    }

    init?(argument: String) {
        guard let value = MovementSource(rawValue: argument) else { return nil }
        self.value = value
    }

    var defaultValueDescription: String {
        value.rawValue
    }

    static var allValueStrings: [String] {
        MovementSource.allCases.map(\.rawValue)
    }
}

struct DpadModeArgument: ExpressibleByArgument {
    var value: DpadMode

    init(_ value: DpadMode) {
        self.value = value
    }

    init?(argument: String) {
        guard let value = DpadMode(rawValue: argument) else { return nil }
        self.value = value
    }

    var defaultValueDescription: String {
        value.rawValue
    }

    static var allValueStrings: [String] {
        DpadMode.allCases.map(\.rawValue)
    }
}
