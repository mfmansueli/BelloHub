//
//  ConsentSource.swift
//  BelloHub
//

/// How a consent was signed (D188): on paper, noted by her (D55, maybe with a photo of the sheet), by link, on the
/// client's phone (G), or in person, on her own iPhone handed to the client (client mode, P4, D240). Every record from
/// before D188 is paper. Stored: never rename a raw value.
enum ConsentSource: String, PersistedEnum, Identifiable {
    case paper
    case link
    case inPerson

    /// Signed by the client herself, with a name and a drawing (by link or in person), so it has a signed copy.
    var isSignedByClient: Bool { self != .paper }

    static let fallback = ConsentSource.paper

    var id: String { rawValue }
}
