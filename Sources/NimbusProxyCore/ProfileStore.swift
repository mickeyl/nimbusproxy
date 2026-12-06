import Foundation

public enum ProfileStoreError: Error, Equatable, LocalizedError {
    case corruptFile(URL)

    public var errorDescription: String? {
        switch self {
            case .corruptFile(let url):
                return "The profile file at \(url.path) is not valid JSON for NimbusProxy profiles."
        }
    }
}

public struct ProfileStore: Sendable {
    public var fileURL: URL

    public init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            self.fileURL = base.appendingPathComponent("NimbusProxy/profiles.json", isDirectory: false)
        }
    }

    public func load() throws -> ProfileLibrary {
        let data = try Data(contentsOf: fileURL)
        do {
            return try JSONDecoder.nimbusProfileDecoder.decode(ProfileLibrary.self, from: data)
        } catch {
            throw ProfileStoreError.corruptFile(fileURL)
        }
    }

    public func loadOrSeed(defaultProfile: MappingProfile = .friendWebGame()) throws -> ProfileLibrary {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            let library = ProfileLibrary(selectedProfileID: defaultProfile.id, profiles: [defaultProfile])
            try save(library)
            return library
        }
        return try load()
    }

    public func save(_ library: ProfileLibrary) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder.nimbusProfileEncoder.encode(library)
        try data.write(to: fileURL, options: .atomic)
    }

    public func backupCorruptFile() throws -> URL? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
        let backupURL = fileURL.appendingPathExtension("corrupt-\(stamp)")
        try FileManager.default.moveItem(at: fileURL, to: backupURL)
        return backupURL
    }
}

private extension JSONEncoder {
    static var nimbusProfileEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

private extension JSONDecoder {
    static var nimbusProfileDecoder: JSONDecoder {
        JSONDecoder()
    }
}
