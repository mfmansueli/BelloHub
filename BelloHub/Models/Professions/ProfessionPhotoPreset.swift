//
//  ProfessionPhotoPreset.swift
//  BelloHub
//

/// A "what to photograph" chip in a photo request (`photoPresets` in the profession catalog): tapping it fills the
/// request's title, its line for the client and how many photos. She can always type her own. Waxing has none, on
/// purpose: its areas are intimate (forms plan, section 10).
struct ProfessionPhotoPreset: Identifiable, Hashable, Codable, Sendable {
    /// Lets a request remember where it came from; the same in every language.
    let key: String
    /// "Your face": what the client is asked to photograph.
    let title: String
    /// "From the front and from each side, in daylight, without makeup."
    let details: String
    /// How many photos the request starts with, within what a photo request allows (1 to 4).
    let count: Int

    var id: String { key }

    static let counts = 1...4

    private enum CodingKeys: String, CodingKey {
        case key, title, details, count
    }

    init(key: String, title: String, details: String, count: Int) {
        self.key = key
        self.title = title
        self.details = details
        self.count = min(max(count, Self.counts.lowerBound), Self.counts.upperBound)
    }

    /// A count outside 1 to 4 in the file is brought inside, never passed on to a request that would refuse it.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            key: container.decode(String.self, forKey: .key), title: container.decode(String.self, forKey: .title),
            details: container.decodeIfPresent(String.self, forKey: .details) ?? "",
            count: container.decodeIfPresent(Int.self, forKey: .count) ?? 1
        )
    }
}
