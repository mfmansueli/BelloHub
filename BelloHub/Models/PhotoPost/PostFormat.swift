//
//  PostFormat.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// The shape of the picture (D143j), in pixels: always 1080 wide, which is what the networks show. In the order the
/// editor lists them; Square is first and is the one it opens with (D143p).
enum PostFormat: String, CaseIterable, Identifiable, Sendable {
    case square
    case feed
    case story

    static let width: CGFloat = 1080

    var id: String { rawValue }

    var size: CGSize {
        switch self {
        case .square: CGSize(width: Self.width, height: 1080)
        case .feed: CGSize(width: Self.width, height: 1350)
        case .story: CGSize(width: Self.width, height: 1920)
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .square: "photoPost.format.square"
        case .feed: "photoPost.format.feed"
        case .story: "photoPost.format.story"
        }
    }
}
