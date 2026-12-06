import Foundation

public struct ProfileLibrary: Codable, Equatable, Sendable {
    public var version: Int
    public var selectedProfileID: UUID?
    public var profiles: [MappingProfile]

    public init(
        version: Int = 1,
        selectedProfileID: UUID? = nil,
        profiles: [MappingProfile]
    ) {
        self.version = version
        self.selectedProfileID = selectedProfileID
        self.profiles = profiles
    }

    public var selectedProfile: MappingProfile? {
        guard let selectedProfileID else { return profiles.first }
        return profiles.first { $0.id == selectedProfileID } ?? profiles.first
    }

    public mutating func select(_ profileID: UUID?) {
        selectedProfileID = profileID
    }

    public mutating func upsert(_ profile: MappingProfile) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
        } else {
            profiles.append(profile)
        }
        if selectedProfileID == nil {
            selectedProfileID = profile.id
        }
    }

    public mutating func remove(_ profileID: UUID) {
        profiles.removeAll { $0.id == profileID }
        if selectedProfileID == profileID {
            selectedProfileID = profiles.first?.id
        }
    }

    private enum CodingKeys: String, CodingKey {
        case version
        case profiles
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        profiles = try container.decode([MappingProfile].self, forKey: .profiles)
        selectedProfileID = nil
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(version, forKey: .version)
        try container.encode(profiles, forKey: .profiles)
    }
}
