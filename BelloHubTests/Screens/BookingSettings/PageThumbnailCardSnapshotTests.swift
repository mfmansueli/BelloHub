//
//  PageThumbnailCardSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `PageThumbnailCard` in every snapshot cell (`ComponentSnapshot`): a full page with a part to check, and a
/// paused page (the skeleton has no text to check). At the accessibility sizes the card is the one "See it as
/// clients do" row (BB17).
@MainActor
@Suite("PageThumbnailCard snapshots")
struct PageThumbnailCardSnapshotTests {
    private static func makePage(paused: [String]? = nil) -> PageThumbnail {
        PageThumbnail(
            link: "bellohub.app/maria-silva-estetica", initials: "MS", name: "Maria Aparecida da Silva Santos",
            detail: "Studio Bella Estética Avançada · Esthetician", place: "Rua Augusta 1200, São Paulo · Zona Sul",
            training: "Brow design, Brow Academy · 2023 · +2",
            services: [
                .init(id: UUID(), name: "Limpeza de pele profunda", length: "1 h 30 min", price: "R$ 180,00"),
                .init(id: UUID(), name: "Design de sobrancelhas", length: "45 min", price: nil),
                .init(id: UUID(), name: "Lash lifting", length: "1 h", price: "From R$ 120,00")
            ],
            pausedLines: paused, firstName: "Maria", attention: [.services, .place]
        )
    }

    @Test("The thumbnail fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("PageThumbnailCard")
            .state("a page with parts to check") { _ in
                PageThumbnailCard(thumbnail: Self.makePage(), onOpen: { _ in }, onSeeWhole: {})
            }
            .state("paused") { _ in
                PageThumbnailCard(
                    thumbnail: Self.makePage(paused: [
                        "Maria is not accepting new bookings right now.",
                        "Back on Monday, January 5. Send a message and you will get a reply."
                    ]),
                    onOpen: { _ in }, onSeeWhole: {}
                )
            }
            .sweep()
    }
}
