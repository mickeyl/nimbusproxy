import XCTest
@testable import NimbusProxyCore

final class NimbusReportParserTests: XCTestCase {
    func testOriginalReportDecodesDpadButtonsAndAxes() throws {
        var report = [UInt8](repeating: 0, count: 17)
        report[0] = 255
        report[4] = 255
        report[6] = 200
        report[10] = 100
        report[13] = 127
        report[14] = 127
        report[15] = 0x81
        report[16] = 0

        let snapshot = try NimbusReportParser.parse(
            model: .original,
            reportID: 0,
            report: report,
            configuration: ProxyConfiguration()
        )

        XCTAssertEqual(snapshot.dpadDirections, [.up])
        XCTAssertTrue(snapshot.pressedButtons.contains(.a))
        XCTAssertTrue(snapshot.pressedButtons.contains(.x))
        XCTAssertFalse(snapshot.pressedButtons.contains(.y))
        XCTAssertTrue(snapshot.pressedButtons.contains(.leftTrigger))
        XCTAssertFalse(snapshot.pressedButtons.contains(.home))
        XCTAssertEqual(snapshot.leftStick.x, 1, accuracy: 0.001)
        XCTAssertEqual(snapshot.leftStick.y, 1, accuracy: 0.001)
        XCTAssertEqual(snapshot.rightStick.x, -1, accuracy: 0.001)
    }

    func testOriginalStrongestDpadSuppressesAccidentalNeighbor() throws {
        var report = [UInt8](repeating: 0, count: 17)
        report[0] = 80
        report[1] = 140

        let strongest = try NimbusReportParser.parse(
            model: .original,
            reportID: 0,
            report: report,
            configuration: ProxyConfiguration(dpadMode: .strongest)
        )
        XCTAssertEqual(strongest.dpadDirections, [.right])

        let independent = try NimbusReportParser.parse(
            model: .original,
            reportID: 0,
            report: report,
            configuration: ProxyConfiguration(dpadMode: .independent)
        )
        XCTAssertEqual(independent.dpadDirections, [.up, .right])
    }

    func testOriginalHomeButtonUsesLowBit() throws {
        var report = [UInt8](repeating: 0, count: 17)
        report[12] = 1

        let snapshot = try NimbusReportParser.parse(
            model: .original,
            reportID: 0,
            report: report,
            configuration: ProxyConfiguration()
        )
        XCTAssertTrue(snapshot.pressedButtons.contains(.home))
    }

    func testPlusReportDecodesDigitalButtonsAxesAndTriggers() throws {
        var report = [UInt8](repeating: 0, count: 8)
        report[0] = 127
        report[1] = 127
        report[4] = 200
        report[5] = 20
        report[6] = 0x01 | 0x10 | 0x80
        report[7] = 0x01 | 0x04 | 0x20

        let snapshot = try NimbusReportParser.parse(
            model: .plus,
            reportID: 0,
            report: report,
            configuration: ProxyConfiguration(buttonThreshold: 0.2)
        )

        XCTAssertEqual(snapshot.dpadDirections, [.up])
        XCTAssertTrue(snapshot.pressedButtons.contains(.a))
        XCTAssertTrue(snapshot.pressedButtons.contains(.y))
        XCTAssertTrue(snapshot.pressedButtons.contains(.leftShoulder))
        XCTAssertTrue(snapshot.pressedButtons.contains(.leftStickClick))
        XCTAssertTrue(snapshot.pressedButtons.contains(.select))
        XCTAssertTrue(snapshot.pressedButtons.contains(.leftTrigger))
        XCTAssertFalse(snapshot.pressedButtons.contains(.rightTrigger))
        XCTAssertEqual(snapshot.leftStick.x, 1, accuracy: 0.001)
        XCTAssertEqual(snapshot.leftStick.y, 1, accuracy: 0.001)
    }

    func testInvalidLengthThrows() {
        XCTAssertThrowsError(
            try NimbusReportParser.parse(
                model: .original,
                reportID: 0,
                report: [0, 1, 2],
                configuration: ProxyConfiguration()
            )
        ) { error in
            XCTAssertEqual(
                error as? NimbusReportParseError,
                .invalidLength(model: .original, expected: 17, actual: 3)
            )
        }
    }
}
