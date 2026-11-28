//
//  WorkplaceModeCards.swift
//  BelloHub
//

import SwiftUI

/// The three choices of where she sees clients (D115), as choice cards with their icon tiles: the setup's step and
/// More, Booking page, Where you see clients use these same cards. Nothing chosen yet shows no card selected; the
/// screens read that as her place.
struct WorkplaceModeCards: View {
    let selection: WorkplaceMode?
    /// `onboarding.workplace` or `workplace`: the cards are `<prefix>.mode.<raw value>`.
    let identifierPrefix: String
    let onChoose: (WorkplaceMode) -> Void

    var body: some View {
        VStack(spacing: Spacing.sm) {
            ForEach(WorkplaceMode.allCases) { mode in
                ChoiceCard(
                    title: Text(mode.title), subtitle: Text(mode.detail), icon: mode.icon,
                    isSelected: selection == mode, identifier: "\(identifierPrefix).mode.\(mode.rawValue)"
                ) { onChoose(mode) }
            }
        }
    }
}
