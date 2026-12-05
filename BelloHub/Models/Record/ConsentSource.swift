//
//  ConsentSource.swift
//  BelloHub
//

/// How a consent was signed (D188): on paper, noted by her (D55, maybe with a photo of the sheet), or by link, on the
/// client's phone (G). Every record from before D188 is paper. Stored: never rename a raw value.
enum ConsentSource: String, PersistedEnum, Identifiable {
    case paper
    case link

    static let fallback = ConsentSource.paper

    var id: String { rawValue }
}
