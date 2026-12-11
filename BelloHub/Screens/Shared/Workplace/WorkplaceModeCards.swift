//
//  WorkplaceModeCards.swift
//  BelloHub
//

import SwiftUI

/// The three choices of where she sees clients (D115), as one checked list with their icon tiles (MR-O1, D274): the
/// setup's step and More, Booking page, Where you see clients use this same list. Nothing chosen yet shows no row
/// checked; the screens read that as her place.
struct WorkplaceModeCards: View {
    let selection: WorkplaceMode?
    /// `onboarding.workplace` or `workplace`: the cards are `<prefix>.mode.<raw value>`.
    let identifierPrefix: String
    let onChoose: (WorkplaceMode) -> Void

    var body: some View {
        InlineChoiceList(
            options: WorkplaceMode.allCases, isSelected: { $0 == selection }, title: { Text($0.title) },
            subtitle: { Text($0.detail) }, icon: { $0.icon }, area: .agenda,
            identifier: { "\(identifierPrefix).mode.\($0.rawValue)" }, onSelect: onChoose
        )
    }
}
