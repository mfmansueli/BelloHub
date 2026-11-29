//
//  TileButtonSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The tile levels of `BelloButtonStyle` (HOME-2, D119) in every snapshot cell (`ComponentSnapshot`): Home's two starts
/// on the page and the next visit's two actions on the hero, side by side in a `FittingRow` with no word cut or split.
@MainActor
@Suite("Tile button snapshots")
struct TileButtonSnapshotTests {
    @Test("The tiles fit in every language, theme, text size and width")
    func tiles() async {
        await ComponentSnapshot("TileButton")
            .state("Home starts") { _ in
                FittingRow(fillsWidth: true) {
                    Button {} label: { TileLabel("home.quick.newAppointment", icon: .plus) }
                        .buttonStyle(.belloPrimaryTile)
                    Button {} label: { TileLabel("home.quick.registerVisit", icon: .compose) }
                        .buttonStyle(.belloSecondaryTile)
                }
            }
            .state("on the hero") { _ in
                HeroCard {
                    FittingRow(fillsWidth: true) {
                        Button {} label: { TileLabel("beforeYouStart.title", icon: .checkCircle) }
                            .buttonStyle(.belloOnHeroTile)
                        Button {} label: { TileLabel("home.next.open", icon: .nextUp) }
                            .buttonStyle(.belloOnHeroTile)
                    }
                }
            }
            .sweep()
    }
}
