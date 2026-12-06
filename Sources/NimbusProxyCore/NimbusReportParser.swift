import Foundation

public enum NimbusReportParseError: Error, Equatable, LocalizedError {
    case invalidLength(model: ControllerModel, expected: Int, actual: Int)

    public var errorDescription: String? {
        switch self {
            case .invalidLength(let model, let expected, let actual):
                return "Invalid \(model.displayName) input report length: expected \(expected) bytes, got \(actual)."
        }
    }
}

public enum NimbusReportParser {
    public static func parse(
        model: ControllerModel,
        reportID: UInt32,
        report: [UInt8],
        configuration: ProxyConfiguration
    ) throws -> ControllerSnapshot {
        let payload = try normalizedPayload(model: model, reportID: reportID, report: report)
        return switch model {
            case .original:
                try parseOriginal(report: payload, configuration: configuration)
            case .plus:
                try parsePlus(report: payload, configuration: configuration)
        }
    }

    private static func normalizedPayload(
        model: ControllerModel,
        reportID: UInt32,
        report: [UInt8]
    ) throws -> [UInt8] {
        let expected = model.expectedReportLength
        if report.count == expected {
            return report
        }
        if report.count == expected + 1, report.first == UInt8(reportID & 0xff) {
            return Array(report.dropFirst())
        }
        if report.count == expected + 1, reportID == 0, report.first == 0 {
            return Array(report.dropFirst())
        }
        throw NimbusReportParseError.invalidLength(model: model, expected: expected, actual: report.count)
    }

    private static func parseOriginal(
        report: [UInt8],
        configuration: ProxyConfiguration
    ) throws -> ControllerSnapshot {
        guard report.count == ControllerModel.original.expectedReportLength else {
            throw NimbusReportParseError.invalidLength(
                model: .original,
                expected: ControllerModel.original.expectedReportLength,
                actual: report.count
            )
        }

        let directions = originalDirections(report: report, configuration: configuration)
        var pressed: Set<LogicalButton> = []
        let buttonBytes: [(LogicalButton, UInt8)] = [
            (.a, report[4]),
            (.b, report[5]),
            (.x, report[6]),
            (.y, report[7]),
            (.leftShoulder, report[8]),
            (.rightShoulder, report[9]),
            (.leftTrigger, report[10]),
            (.rightTrigger, report[11])
        ]
        for (button, pressure) in buttonBytes where analogPressed(pressure, threshold: configuration.buttonThreshold) {
            pressed.insert(button)
        }
        if report[12] & 0x01 != 0 {
            pressed.insert(.home)
        }

        return ControllerSnapshot(
            dpadDirections: directions,
            pressedButtons: pressed,
            leftStick: StickAxes(x: axis(report[13]), y: axis(report[14])),
            rightStick: StickAxes(x: axis(report[15]), y: axis(report[16]))
        )
    }

    private static func originalDirections(
        report: [UInt8],
        configuration: ProxyConfiguration
    ) -> Set<Direction> {
        let pressures: [(Direction, UInt8)] = [
            (.up, report[0]),
            (.right, report[1]),
            (.down, report[2]),
            (.left, report[3])
        ]
        let threshold = configuration.dpadThreshold

        switch configuration.dpadMode {
            case .strongest:
                guard let (direction, pressure) = pressures.max(by: { $0.1 < $1.1 }),
                      analogPressed(pressure, threshold: threshold) else {
                    return []
                }
                return [direction]
            case .independent:
                return Set(pressures.compactMap { direction, pressure in
                    analogPressed(pressure, threshold: threshold) ? direction : nil
                })
        }
    }

    private static func parsePlus(
        report: [UInt8],
        configuration: ProxyConfiguration
    ) throws -> ControllerSnapshot {
        guard report.count == ControllerModel.plus.expectedReportLength else {
            throw NimbusReportParseError.invalidLength(
                model: .plus,
                expected: ControllerModel.plus.expectedReportLength,
                actual: report.count
            )
        }

        let buttons1 = report[6]
        let buttons2 = report[7]
        var directions: Set<Direction> = []
        if buttons1 & 0x01 != 0 { directions.insert(.up) }
        if buttons1 & 0x02 != 0 { directions.insert(.right) }
        if buttons1 & 0x04 != 0 { directions.insert(.down) }
        if buttons1 & 0x08 != 0 { directions.insert(.left) }

        var pressed: Set<LogicalButton> = []
        if buttons1 & 0x10 != 0 { pressed.insert(.a) }
        if buttons1 & 0x20 != 0 { pressed.insert(.b) }
        if buttons1 & 0x40 != 0 { pressed.insert(.x) }
        if buttons1 & 0x80 != 0 { pressed.insert(.y) }
        if buttons2 & 0x01 != 0 { pressed.insert(.leftShoulder) }
        if buttons2 & 0x02 != 0 { pressed.insert(.rightShoulder) }
        if buttons2 & 0x04 != 0 { pressed.insert(.leftStickClick) }
        if buttons2 & 0x08 != 0 { pressed.insert(.rightStickClick) }
        if buttons2 & 0x10 != 0 { pressed.insert(.home) }
        if buttons2 & 0x20 != 0 { pressed.insert(.select) }
        if buttons2 & 0x40 != 0 { pressed.insert(.start) }
        if analogPressed(report[4], threshold: configuration.buttonThreshold) { pressed.insert(.leftTrigger) }
        if analogPressed(report[5], threshold: configuration.buttonThreshold) { pressed.insert(.rightTrigger) }

        return ControllerSnapshot(
            dpadDirections: directions,
            pressedButtons: pressed,
            leftStick: StickAxes(x: axis(report[0]), y: axis(report[1])),
            rightStick: StickAxes(x: axis(report[2]), y: axis(report[3]))
        )
    }

    private static func analogPressed(_ value: UInt8, threshold: Double) -> Bool {
        Double(value) / 255 >= threshold
    }

    private static func axis(_ byte: UInt8) -> Double {
        let signed = Int8(bitPattern: byte)
        return max(-1, min(1, Double(signed) / 127))
    }
}
