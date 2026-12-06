import XCTest
@testable import NimbusProxyCore

final class ProfileStoreTests: XCTestCase {
    func testStoreSeedsDefaultProfileWithoutPersistingSelection() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let fileURL = directory.appendingPathComponent("profiles.json")
        let store = ProfileStore(fileURL: fileURL)

        let seeded = try store.loadOrSeed()
        XCTAssertEqual(seeded.profiles.count, 1)
        XCTAssertEqual(seeded.selectedProfile, seeded.profiles.first)

        var changed = seeded
        let additional = MappingProfile(name: "Second", mappings: [])
        changed.upsert(additional)
        changed.select(additional.id)
        try store.save(changed)

        let loaded = try store.load()
        XCTAssertEqual(loaded.profiles.count, 2)
        XCTAssertEqual(loaded.selectedProfile, seeded.profiles.first)
        XCTAssertNil(loaded.selectedProfileID)
    }

    func testStoreReportsCorruptFile() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let fileURL = directory.appendingPathComponent("profiles.json")
        try Data("not json".utf8).write(to: fileURL)
        let store = ProfileStore(fileURL: fileURL)

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? ProfileStoreError, .corruptFile(fileURL))
        }
    }

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("nimbusproxy-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}
