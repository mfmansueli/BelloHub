//
//  View+HeroRaised.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A quiet chip or row on a hero: the lighter graphite with a line at its edge, so it reads as one thing inside the
    /// card and not as part of its glow.
    func heroRaised(cornerRadius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(HeroPalette.raised, in: shape)
            .overlay { shape.strokeBorder(HeroPalette.raisedEdge, lineWidth: 1) }
    }
}
