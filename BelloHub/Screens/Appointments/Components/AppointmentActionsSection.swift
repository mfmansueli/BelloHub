//
//  AppointmentActionsSection.swift
//  BelloHub
//

import SwiftUI

/// The visit's other actions, under its content, in the order `AppointmentActionRules` gives: one group of
/// full-width buttons one above the other (the owner chose stacked buttons over tiles, D123, D127), all in the same
/// secondary look; No-show and Cancel take its destructive tone, since their sheets confirm a destructive step
/// (VISIT-2 item 44, D140d: three looks in one group read as three kinds of thing). The main action is not here:
/// `AppointmentPrimaryBar` pins it to the bottom. It decides nothing: it draws the layout it is given and reports
/// the tap.
struct AppointmentActionsSection: View {
    let layout: AppointmentActionLayout
    let isWorking: Bool
    let onAction: (AppointmentAction) -> Void

    var body: some View {
        if !actions.isEmpty {
            VStack(spacing: Spacing.sm) {
                ForEach(actions, id: \.self) { action in
                    Button(role: action.isDestructive ? .destructive : nil) { onAction(action) } label: {
                        Label { Text(action.title) } icon: { Image(icon: action.icon) }
                    }
                    .buttonStyle(action.isDestructive ? .belloDestructive : .belloSecondary)
                    .disabled(isWorking)
                    .accessibilityIdentifier("appointment.\(action.rawValue)Button")
                }
            }
        }
    }

    /// The quick ones first, then the rest, with the destructive ones last so a slip lands on a safe button.
    private var actions: [AppointmentAction] {
        layout.quick + layout.secondary.filter { !$0.isDestructive } + layout.secondary.filter(\.isDestructive)
    }
}
