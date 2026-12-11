//
//  ReviewRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// "Check what I understood" rows (CV-DT6–DT8) in every snapshot cell (`ComponentSnapshot`): used, replacing an
/// answer (before → now), a new word for this visit only, and unchecked.
@MainActor
@Suite("Review row snapshots")
struct ReviewRowSnapshotTests {
    @Test("A dictated row reads whole in every state, language, theme, text size and width")
    func rows() async {
        await ComponentSnapshot("ReviewRow")
            .state("used, before → now, new word, not used") { _ in
                ListCard {
                    ReviewRow(proposal: Self.proposal("Áreas", "Zona T", previous: "Testa")) { _ in }
                    ReviewRow(proposal: Self.proposal(
                        "Produtos e ativos", "Ácido mandélico\nÁcido tranexâmico", input: .products,
                        newWords: ["Ácido tranexâmico"]
                    )) { _ in }
                    ReviewRow(proposal: Self.proposal("Reação", "Eritema leve", decision: .dropped)) { _ in }
                }
            }
            .sweep()
    }

    private static func proposal(
        _ name: String, _ value: String, input: TreatmentFormField.Input = .text, previous: String? = nil,
        newWords: [String] = [], decision: ReviewProposal.Decision = .accepted
    ) -> ReviewProposal {
        ReviewProposal(
            field: TreatmentFormField(key: name, name: name, input: input, role: .generic), proposed: value,
            previous: previous, newWords: newWords, decision: decision
        )
    }
}
