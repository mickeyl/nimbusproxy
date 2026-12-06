import XCTest
@testable import NimbusProxyCore

final class ProxyMapperTests: XCTestCase {
    func testDpadAndDefaultButtonsMapToKeyboardKeys() {
        let snapshot = ControllerSnapshot(
            dpadDirections: [.up, .left],
            pressedButtons: [.a, .x, .y]
        )

        let keys = ProxyMapper.outputKeys(for: snapshot, configuration: ProxyConfiguration())

        XCTAssertEqual(keys, [.arrowUp, .arrowLeft, .space, .digit1, .digit2])
    }

    func testLeftStickPositiveYMeansUp() {
        let snapshot = ControllerSnapshot(
            leftStick: StickAxes(x: -0.8, y: 0.8)
        )

        let keys = ProxyMapper.outputKeys(
            for: snapshot,
            configuration: ProxyConfiguration(movement: .leftStick)
        )

        XCTAssertEqual(keys, [.arrowUp, .arrowLeft])
    }

    func testDeadzoneSuppressesSmallStickDeflection() {
        let snapshot = ControllerSnapshot(
            leftStick: StickAxes(x: 0.2, y: -0.2)
        )

        let keys = ProxyMapper.outputKeys(
            for: snapshot,
            configuration: ProxyConfiguration(movement: .leftStick)
        )

        XCTAssertTrue(keys.isEmpty)
    }

    func testTransitionsReleaseBeforePressInStableOrder() {
        let transitions = ProxyMapper.transitions(
            from: [.arrowUp, .space],
            to: [.arrowDown, .space, .digit2]
        )

        XCTAssertEqual(transitions, [
            .keyUp(.arrowUp),
            .keyDown(.digit2),
            .keyDown(.arrowDown)
        ])
    }

    func testRemappedButtons() {
        let snapshot = ControllerSnapshot(
            pressedButtons: [.leftShoulder, .rightShoulder, .rightTrigger]
        )
        let configuration = ProxyConfiguration(
            fireButton: .rightTrigger,
            lightButton: .leftShoulder,
            markerButton: .rightShoulder
        )

        let keys = ProxyMapper.outputKeys(for: snapshot, configuration: configuration)

        XCTAssertEqual(keys, [.space, .digit1, .digit2])
    }
}
