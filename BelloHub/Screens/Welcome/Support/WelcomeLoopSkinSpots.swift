//
//  WelcomeLoopSkinSpots.swift
//  BelloHub
//

import CoreGraphics

/// The marks of the illustrated cheek "before" (canvas boas-vindas-v2-2026-12): soft freckles and a few light brown sun
/// spots, in a 350 x 232 drawing. Nothing red, nothing raised: no wound, acne or inflammation, and no promise of a
/// result (the "Illustration" tag stays on it). "After" is the same skin, even. Made by a seeded generator (the
/// canvas's Park-Miller, seed 7), so every iPhone and every test draws the same cheek.
enum WelcomeLoopSkinSpots {
    struct Spot: Equatable, Sendable {
        let center: CGPoint
        let radius: CGFloat
        let opacity: Double
    }

    static let canvas = CGSize(width: 350, height: 232)

    /// The 64 freckles, gathered on the cheekbone.
    static let freckles: [Spot] = {
        var generator = Generator(seed: 7)
        return (0..<64).map { _ in
            let angle = generator.next() * 2 * Double.pi
            let distance = pow(generator.next(), 0.7)
            let across = 175 + cos(angle) * distance * 125 + (generator.next() - 0.5) * 20
            let down = 112 + sin(angle) * distance * 62
            let radius = 1.2 + generator.next() * 2.2
            let opacity = (0.26 + generator.next() * 0.3) * 0.85
            return Spot(center: CGPoint(x: across, y: down), radius: radius, opacity: opacity)
        }
    }()

    /// The five larger, fainter sun spots.
    static let sunSpots: [Spot] = [
        Spot(center: CGPoint(x: 118, y: 96), radius: 9, opacity: 0.22),
        Spot(center: CGPoint(x: 214, y: 74), radius: 7, opacity: 0.2),
        Spot(center: CGPoint(x: 252, y: 138), radius: 10, opacity: 0.18),
        Spot(center: CGPoint(x: 150, y: 150), radius: 6.5, opacity: 0.2),
        Spot(center: CGPoint(x: 86, y: 138), radius: 7.5, opacity: 0.17)
    ]

    /// Park-Miller's minimal standard generator, as the canvas used it.
    private struct Generator {
        private var seed: Int

        init(seed: Int) {
            self.seed = seed
        }

        mutating func next() -> Double {
            seed = (seed * 16_807) % 2_147_483_647
            return Double(seed - 1) / 2_147_483_646
        }
    }
}
