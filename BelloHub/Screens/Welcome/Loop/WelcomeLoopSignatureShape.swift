//
//  WelcomeLoopSignatureShape.swift
//  BelloHub
//

import SwiftUI

/// The client's signature (`WelcomeLoopSignature`), stretched to the frame it is drawn in.
struct WelcomeLoopSignatureShape: Shape {
    func path(in rect: CGRect) -> Path {
        let size = WelcomeLoopSignature.size
        let across = rect.width / size.width, down = rect.height / size.height
        func place(_ point: CGPoint) -> CGPoint {
            CGPoint(x: rect.minX + point.x * across, y: rect.minY + point.y * down)
        }
        var path = Path()
        path.move(to: place(WelcomeLoopSignature.start))
        for piece in WelcomeLoopSignature.pieces {
            path.addCurve(to: place(piece.end), control1: place(piece.control1), control2: place(piece.control2))
        }
        return path
    }
}
