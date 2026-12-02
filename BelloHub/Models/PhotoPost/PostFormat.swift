//
//  PostFormat.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// The shape of the picture (D143j), in pixels: always 1080 wide, which is what the networks show.
enum PostFormat: String, CaseIterable, Identifiable, Sendable {
    case feed
    case story
    case square

    static let width: CGFloat = 1080

    var id: String { rawValue }

    var size: CGSize {
        switch self {
        case .feed: CGSize(width: Self.width, height: 1350)
        case .story: CGSize(width: Self.width, height: 1920)
        case .square: CGSize(width: Self.width, height: 1080)
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .feed: "photoPost.format.feed"
        case .story: "photoPost.format.story"
        case .square: "photoPost.format.square"
        }
    }
}
