//
//  Motion+Effects.swift
//  BelloHub
//

import Foundation

extension Motion {
    /// The rhythm of the Pro effects (D178, canvas design/prototype/plano-pro-2026-12). Each one is a decoration that
    /// moves by itself (`AmbientTimeline`): still with Reduce Motion, in Low Power Mode, in UI tests and in pictures,
    /// and it stops after `Motion.ambientLimit`.
    enum Effect {
        /// One slow drift of the aurora's fastest cloud, there and back. The others take 1.2 and 1.4 times as long.
        static let auroraRound: TimeInterval = 22
        /// One twinkle of a sparkle.
        static let twinkle: TimeInterval = 3.2
        /// One rise and fall of a floating icon, and how high it rises.
        static let float: TimeInterval = 6
        static let floatDistance: CGFloat = 6
        /// From one gloss over the icon to the next; the gloss crosses in the last part of it.
        static let gloss: TimeInterval = 6
        static let glossCrossing = 0.45
        /// One pass of the light over metal words.
        static let metal: TimeInterval = 4
        /// One full turn of a chosen plan's border.
        static let borderTurn: TimeInterval = 6
        /// One pass of the member card's sheen, there and back.
        static let holo: TimeInterval = 10
        /// One full turn of the welcome's light rays.
        static let raysTurn: TimeInterval = 40
        /// The fastest and the slowest fall of a piece of confetti.
        static let confettiFastest: TimeInterval = 2.6
        static let confettiSlowest: TimeInterval = 4
        /// The welcome's icon pops in.
        static let pop = 0.9

        /// A smooth there-and-back: 0 at rest, 1 halfway through `period`, 0 again at its end.
        static func swing(_ elapsed: TimeInterval, period: TimeInterval) -> CGFloat {
            guard period > 0 else { return 0 }
            return CGFloat((1 - cos(2 * .pi * elapsed / period)) / 2)
        }

        /// How far through its current round a loop of `period` is, 0 up to 1.
        static func cycle(_ elapsed: TimeInterval, period: TimeInterval) -> Double {
            guard period > 0 else { return 0 }
            let rounds = elapsed / period
            return rounds - rounds.rounded(.down)
        }
    }
}
