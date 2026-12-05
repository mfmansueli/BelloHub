//
//  ClientPhotoCounts.swift
//  BelloHub
//

import Foundation

/// How many of a client's photos each visibility has, in one line ("For the client: 2 · Private: 5 · Portfolio: 1").
enum ClientPhotoCounts {
    static func text(_ photos: [Photo], locale: Locale) -> String {
        let shared = photos.filter { $0.visibility == .shareWithClient }.count
        let privateCount = photos.filter { $0.visibility == .professionalOnly }.count
        let portfolio = photos.filter { $0.visibility == .portfolio }.count
        return LocalizedStringResource(
            "clientRecord.documents.photoCounts",
            defaultValue: "For the client: \(shared) · Private: \(privateCount) · Portfolio: \(portfolio)"
        ).resolved(in: locale)
    }
}
