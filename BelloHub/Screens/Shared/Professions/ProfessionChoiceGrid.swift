//
//  ProfessionChoiceGrid.swift
//  BelloHub
//

import SwiftUI

/// The profession cards (D115): one tile card per profession, with its icon, in two columns while every word of
/// every name fits a column (`FittingGrid` + `WordFitLayout`); one column when a word cannot fit. With thirteen
/// professions (D181) the grid scrolls on a small iPhone. The setup's step and Account, Profession share it.
struct ProfessionChoiceGrid: View {
    let entries: [ProfessionEntry]
    let isSelected: (ProfessionID) -> Bool
    /// `onboarding.profession` or `profession`: the cards are `<prefix>.choice.<id>`.
    let identifierPrefix: String
    let onToggle: (ProfessionID) -> Void

    var body: some View {
        FittingGrid(spacing: Spacing.sm) {
            ForEach(entries) { entry in
                ChoiceCard(
                    title: entry.name, icon: entry.id.icon, layout: .tile, isSelected: isSelected(entry.id),
                    identifier: "\(identifierPrefix).choice.\(entry.id.rawValue)"
                ) { onToggle(entry.id) }
            }
        }
    }
}
