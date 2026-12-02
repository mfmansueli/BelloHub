//
//  PhotoVisibility.swift
//  BelloHub
//

/// Who may see a photo, her choice (D143m). Private by default. It sends nothing anywhere: it is her own mark, and the
/// client's copy of an exported record holds only the photos that are not private.
enum PhotoVisibility: String, PersistedEnum {
    case professionalOnly
    case shareWithClient
    case portfolio

    /// An unknown value must never widen who sees a photo.
    static let fallback = PhotoVisibility.professionalOnly
}
