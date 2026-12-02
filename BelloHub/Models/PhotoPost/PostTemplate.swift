//
//  PostTemplate.swift
//  BelloHub
//

import Foundation

/// How a post arranges the photos (D143j).
enum PostTemplate: String, CaseIterable, Identifiable, Sendable {
    case sideBySide
    case split
    case carousel
    case progress
    case dark
    case story

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .sideBySide: "photoPost.template.sideBySide"
        case .split: "photoPost.template.split"
        case .carousel: "photoPost.template.carousel"
        case .progress: "photoPost.template.progress"
        case .dark: "photoPost.template.dark"
        case .story: "photoPost.template.story"
        }
    }

    /// The fewest photos the template makes sense with: one photo has nothing to stand beside, and Progress is for
    /// three moments or more.
    var minimumPhotos: Int {
        switch self {
        case .sideBySide, .dark, .story: 1
        case .split, .carousel: 2
        case .progress: 3
        }
    }

    static func available(photoCount: Int) -> [PostTemplate] {
        allCases.filter { photoCount >= $0.minimumPhotos }
    }
}
