import XCTest
@testable import NimbusProxyCore

final class ProfileMappingTests: XCTestCase {
    func testDefaultProfileSeedsFriendWebGameMapping() {
        let profile = MappingProfile.friendWebGame()

        XCTAssertEqual(profile.mappings.count, 11)
        XCTAssertEqual(profile.mappings.first { $0.input == .a }?.key, .space)
        XCTAssertEqual(profile.mappings.first { $0.input == .x }?.key, .digit1)
        XCTAssertEqual(profile.mappings.first { $0.input == .y }?.key, .digit2)
        XCTAssertEqual(profile.mappings.first { $0.input == .x }?.repeats, false)
        XCTAssertFalse(profile.name.isEmpty)
        XCTAssertFalse(profile.note.isEmpty)
    }

    func testActiveInputsCombineDpadStickAndButtons() {
        let snapshot = ControllerSnapshot(
            dpadDirections: [.up],
            pressedButtons: [.a, .leftTrigger],
            leftStick: StickAxes(x: -0.8, y: 0.8)
        )

        let inputs = ProfileMapper.activeInputs(for: snapshot, configuration: ProxyConfiguration())

        XCTAssertTrue(inputs.contains(.dpadUp))
        XCTAssertTrue(inputs.contains(.leftStickUp))
        XCTAssertTrue(inputs.contains(.leftStickLeft))
        XCTAssertTrue(inputs.contains(.a))
        XCTAssertTrue(inputs.contains(.leftTrigger))
    }

    func testProfileMapperDeduplicatesDpadAndStickOutputs() {
        let profile = MappingProfile.friendWebGame()
        let snapshot = ControllerSnapshot(
            dpadDirections: [.up],
            leftStick: StickAxes(x: 0, y: 0.9)
        )

        let keys = ProfileMapper.outputKeys(
            for: snapshot,
            profile: profile,
            configuration: ProxyConfiguration()
        )

        XCTAssertEqual(keys, [.arrowUp])
    }

    func testDisabledMappingIsIgnored() {
        var profile = MappingProfile.friendWebGame()
        let index = profile.mappings.firstIndex { $0.input == .a }!
        profile.mappings[index].isEnabled = false
        let snapshot = ControllerSnapshot(pressedButtons: [.a])

        let keys = ProfileMapper.outputKeys(
            for: snapshot,
            profile: profile,
            configuration: ProxyConfiguration()
        )

        XCTAssertFalse(keys.contains(.space))
    }

    func testRepeatDecisionUsesAnyEnabledRepeatingMapping() {
        var profile = MappingProfile.friendWebGame()
        let index = profile.mappings.firstIndex { $0.input == .dpadUp }!
        profile.mappings[index].repeats = false

        XCTAssertEqual(profile.repeatDecision(for: .arrowUp), true)
        XCTAssertEqual(profile.repeatDecision(for: .digit1), false)
        XCTAssertNil(profile.repeatDecision(for: KeyboardKey(keyCode: 99)))
    }

    func testProfileLibraryRoundTripsAsJSON() throws {
        let profile = MappingProfile.friendWebGame()
        let library = ProfileLibrary(selectedProfileID: profile.id, profiles: [profile])

        let data = try JSONEncoder().encode(library)
        let decoded = try JSONDecoder().decode(ProfileLibrary.self, from: data)

        XCTAssertEqual(decoded.profiles, library.profiles)
        XCTAssertNil(decoded.selectedProfileID)
        XCTAssertEqual(decoded.selectedProfile, profile)
    }

    func testUnknownCapturedKeyRoundTrips() throws {
        let key = KeyboardKey(keyCode: 117)
        let data = try JSONEncoder().encode(key)
        let decoded = try JSONDecoder().decode(KeyboardKey.self, from: data)

        XCTAssertEqual(decoded, key)
        XCTAssertEqual(decoded.identifier, "keycode-117")
    }
}
