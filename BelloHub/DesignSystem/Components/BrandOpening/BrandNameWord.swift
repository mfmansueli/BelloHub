//
//  BrandNameWord.swift
//  BelloHub
//

import SwiftUI

/// One of the two words of the brand name, drawn in the square, round letters the owner chose (D165: Rubik Bold
/// outlines as vector images, so no font is bundled). Both words share one size: the sizes here are shares of the
/// letter size.
enum BrandNameWord: String, CaseIterable {
    case bello = "BrandWordBello"
    case hub = "BrandWordHub"

    /// Width over the letter size.
    var width: CGFloat {
        switch self {
        case .bello: 2.311
        case .hub: 1.877
        }
    }

    /// Height of the drawing over the letter size, the same for both words.
    static let height: CGFloat = 0.72
    /// Space between the two lines over the letter size.
    static let gap: CGFloat = 0.156

    var image: Image { Image(rawValue) }
}
