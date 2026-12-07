//
//  WelcomeLoopSkin.swift
//  BelloHub
//

import SwiftUI

/// The illustrated cheek of the welcome loop's before and after (D194): a close-up of skin with no face and no person,
/// drawn rather than photographed, so it stays sharp at every size and is the same in every language. Before: soft
/// freckles and light brown sun spots (`WelcomeLoopSkinSpots`); after: the same skin, smooth and even. Nothing red,
/// nothing that reads as a wound, acne or inflammation; the "Illustration" tag stays on it wherever it shows.
/// Filled like a photo ("slice"): the 350 x 232 drawing covers the frame it is given.
struct WelcomeLoopSkin: View, Equatable {
    enum Kind: Equatable {
        case before
        case after
    }

    let kind: Kind

    var body: some View {
        Canvas { context, size in
            draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let drawing = WelcomeLoopSkinSpots.canvas
        let zoom = max(size.width / drawing.width, size.height / drawing.height)
        context.translateBy(x: (size.width - drawing.width * zoom) / 2, y: (size.height - drawing.height * zoom) / 2)
        context.scaleBy(x: zoom, y: zoom)
        let whole = Path(CGRect(origin: .zero, size: drawing))
        context.fill(whole, with: .linearGradient(
            Gradient(stops: [
                .init(color: WelcomeLoopPalette.skin[0], location: 0),
                .init(color: WelcomeLoopPalette.skin[1], location: 0.6),
                .init(color: WelcomeLoopPalette.skin[2], location: 1)
            ]),
            startPoint: .zero, endPoint: CGPoint(x: drawing.width * 0.55, y: drawing.height)
        ))
        context.fill(pores, with: .color(WelcomeLoopPalette.pore.opacity(0.1)))
        context.fill(whole, with: .radialGradient(
            Gradient(colors: [WelcomeLoopPalette.skinShade.opacity(0.5), WelcomeLoopPalette.skinShade.opacity(0)]),
            center: CGPoint(x: drawing.width * 1.08, y: drawing.height * 0.62), startRadius: 0,
            endRadius: drawing.width * 0.62
        ))
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3))
            var fold = Path()
            fold.move(to: CGPoint(x: -12, y: 30))
            fold.addCurve(to: CGPoint(x: 2, y: 240), control1: CGPoint(x: 34, y: 86), control2: CGPoint(x: 36, y: 158))
            layer.stroke(fold, with: .color(WelcomeLoopPalette.skinFold.opacity(0.16)), lineWidth: 26)
        }
        switch kind {
        case .before: drawMarks(in: &context)
        case .after: context.fill(whole, with: .color(WelcomeLoopPalette.evenTone.opacity(0.1)))
        }
        drawGlow(in: &context, strength: kind == .before ? 0.7 : 1)
    }

    /// The skin's grain: two faint dots in every 7 point square.
    private var pores: Path {
        var path = Path()
        let drawing = WelcomeLoopSkinSpots.canvas
        for row in stride(from: CGFloat(0), to: drawing.height, by: 7) {
            for column in stride(from: CGFloat(0), to: drawing.width, by: 7) {
                path.addEllipse(in: CGRect(x: column + 1.45, y: row + 2.45, width: 1.1, height: 1.1))
                path.addEllipse(in: CGRect(x: column + 5.1, y: row + 5.6, width: 0.8, height: 0.8))
            }
        }
        return path
    }

    private func drawMarks(in context: inout GraphicsContext) {
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3))
            for spot in WelcomeLoopSkinSpots.sunSpots {
                layer.fill(circle(spot), with: .color(WelcomeLoopPalette.sunSpot.opacity(spot.opacity)))
            }
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 0.8))
            for spot in WelcomeLoopSkinSpots.freckles {
                layer.fill(circle(spot), with: .color(WelcomeLoopPalette.freckle.opacity(spot.opacity)))
            }
        }
    }

    /// The light on the cheekbone: an oval glow.
    private func drawGlow(in context: inout GraphicsContext, strength: Double) {
        context.drawLayer { layer in
            layer.translateBy(x: 160, y: 86)
            layer.scaleBy(x: 1, y: 62.0 / 150)
            let glow = Path(ellipseIn: CGRect(x: -150, y: -150, width: 300, height: 300))
            layer.fill(glow, with: .radialGradient(
                Gradient(colors: [
                    WelcomeLoopPalette.skinGlow.opacity(0.55 * strength), WelcomeLoopPalette.skinGlow.opacity(0)
                ]),
                center: .zero, startRadius: 0, endRadius: 150
            ))
        }
    }

    private func circle(_ spot: WelcomeLoopSkinSpots.Spot) -> Path {
        Path(ellipseIn: CGRect(
            x: spot.center.x - spot.radius, y: spot.center.y - spot.radius, width: spot.radius * 2,
            height: spot.radius * 2
        ))
    }
}

#Preview {
    HStack {
        WelcomeLoopSkin(kind: .before)
        WelcomeLoopSkin(kind: .after)
    }
    .frame(height: 200)
}
