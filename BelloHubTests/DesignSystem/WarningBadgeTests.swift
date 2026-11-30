//
//  WarningBadgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// HOME-3: the iCloud badge on Home's avatar never covers her initials or the face in her photo. Its disc sits on the
/// avatar's outer edge at the bottom corner, and only its page-colored ring may overlap the circle, at every text size
/// (the disc grows with Dynamic Type up to xxxLarge) and both avatar sizes (48 pt, 44 pt at the accessibility sizes).
@Suite("WarningBadge")
struct WarningBadgeTests {
    private static let diameters: [CGFloat] = [48, 44]

    /// The distance from the avatar's center to the nearest point of the badge's disc, and how far the disc reaches
    /// past the avatar's corner on each axis.
    private func placement(diameter: CGFloat, typeSize: DynamicTypeSize) -> (inner: CGFloat, overhang: CGFloat) {
        let badge = IconMetrics.scaled(22, for: min(typeSize, WarningBadge.largestSize))
        let center = diameter - badge / 2 + WarningBadge.shift(diameter: diameter, badge: badge)
        let centerDistance = (center - diameter / 2) * 2.squareRoot()
        return (centerDistance - badge / 2, center + badge / 2 - diameter)
    }

    @Test("Only the badge's ring overlaps the avatar, at every text size", arguments: diameters)
    func staysOnTheEdge(diameter: CGFloat) {
        for typeSize in DynamicTypeSize.allCases {
            let inner = placement(diameter: diameter, typeSize: typeSize).inner
            #expect(
                abs(inner - (diameter / 2 - WarningBadge.ring)) < 0.01,
                "\(typeSize): the disc reaches \(inner) pt from the center of a \(diameter) pt avatar"
            )
        }
    }

    @Test("The badge stays within the page's side margin", arguments: diameters)
    func staysInTheGutter(diameter: CGFloat) {
        for typeSize in DynamicTypeSize.allCases {
            let overhang = placement(diameter: diameter, typeSize: typeSize).overhang
            #expect(overhang > 0 && overhang < Spacing.gutter, "\(typeSize): \(overhang) pt past the avatar")
        }
    }
}
