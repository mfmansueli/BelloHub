//
//  PhotoKind.swift
//  BelloHub
//

enum PhotoKind: String, PersistedEnum, Identifiable {
    case before
    case after
    case progress

    static let fallback = PhotoKind.progress

    var id: String { rawValue }
}
