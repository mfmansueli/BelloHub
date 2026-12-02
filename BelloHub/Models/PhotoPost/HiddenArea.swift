//
//  HiddenArea.swift
//  BelloHub
//

import CoreGraphics

/// A part of a photo to blur, in photo units (`TurnedBox`).
enum HiddenArea: Hashable, Sendable {
    case band(TurnedBox)
    case oval(TurnedBox)
    case stroke(BrushStroke)

    /// How thick the area is: the blur grows with it, so a face seen close is as unrecognizable as one far away.
    var thickness: CGFloat {
        switch self {
        case .band(let box): box.size.height
        case .oval(let box): min(box.size.width, box.size.height)
        case .stroke(let stroke): stroke.width
        }
    }
}
