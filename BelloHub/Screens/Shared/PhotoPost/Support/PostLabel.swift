//
//  PostLabel.swift
//  BelloHub
//

import Foundation

/// The word on a photo of the post.
enum PostLabel: Equatable, Sendable {
    case kind(PhotoKind)
    case session(Int)

    func text(in locale: Locale) -> String {
        switch self {
        case .kind(let kind):
            kind.title.resolved(in: locale)
        case .session(let number):
            LocalizedStringResource("photoPost.session", defaultValue: "Session \(number)").resolved(in: locale)
        }
    }
}
