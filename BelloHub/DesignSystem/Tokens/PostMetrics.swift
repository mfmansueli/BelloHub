//
//  PostMetrics.swift
//  BelloHub
//

import CoreGraphics

/// Distances and radii of the picture she publishes, in pixels of its 1080 px canvas (D143j, the approved canvas).
enum PostMetrics {
    static let margin: CGFloat = 64
    /// Instagram's own advice for a 1920 px story: nothing to read in the first 250 px.
    static let storyTop: CGFloat = 250
    static let gap: CGFloat = 26
    static let footer: CGFloat = 120
    static let photoRadius: CGFloat = 46
    static let labelInset: CGFloat = 30
    static let labelPadding = CGSize(width: 30, height: 14)
    /// Half the height of a word alone, so a word alone is a capsule and a word over its date keeps the same corners.
    static let labelRadius: CGFloat = 34
    /// A photo narrower or shorter than this (three or four sessions in a square) has smaller margins around its label,
    /// so a long date fits and more of the photo shows.
    static let smallPhoto: CGFloat = 400
    static let smallPhotoLabelInset: CGFloat = 16
    static let smallPhotoLabelPadding = CGSize(width: 18, height: 10)
    static let mark: CGFloat = 46
    static let markGap: CGFloat = 16
    /// Between her name and the mark.
    static let footerGap: CGFloat = 40
    static let dividerWidth: CGFloat = 8
    static let dividerKnob: CGFloat = 100
    /// The brush, as wide as a fingertip on the enlarged preview.
    static let brush: CGFloat = 96
}
