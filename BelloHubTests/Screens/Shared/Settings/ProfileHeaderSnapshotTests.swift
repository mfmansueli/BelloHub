//
//  ProfileHeaderSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The words of her header on More and Quick access in every snapshot cell (`ComponentSnapshot`).
@MainActor
@Suite("ProfileHeader snapshots")
struct ProfileHeaderSnapshotTests {
    @Test("Her name and headline fit in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("ProfileHeaderLabel")
            .state("name and headline") { _ in
                ProfileHeaderLabel(name: "Maria Fernanda Silva", headline: "Esthetician · Brazil")
            }
            .state("on the dark card of More") { _ in
                HeroCard {
                    ProfileHeaderLabel(
                        name: "Maria Fernanda Silva", headline: "Esthetician · Brazil", isOnHero: true
                    )
                }
            }
            .state("only a name") { _ in ProfileHeaderLabel(name: "Ana", headline: "") }
            .sweep()
    }
}
