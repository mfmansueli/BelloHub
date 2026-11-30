//
//  AppointmentActionsSection.swift
//  BelloHub
//

import SwiftUI

/// The visit's other actions, under its content, laid out as `AppointmentActionRules` says: the quick ones as
/// full-width buttons one above the other (the owner chose stacked buttons over tiles, D123, D127), then the text
/// links. The main action is not here: `AppointmentPrimaryBar` pins it to the bottom. It decides nothing: it draws
/// the layout it is given and reports the tap.
struct AppointmentActionsSection: View {
    let layout: AppointmentActionLayout
    let isWorking: Bool
    let onAction: (AppointmentAction) -> Void

    var body: some View {
        VStack(spacing: Spacing.md) {
            if !layout.quick.isEmpty {
                VStack(spacing: Spacing.sm) {
                    ForEach(layout.quick, id: \.self) { action in
                        Button { onAction(action) } label: {
                            Label { Text(action.title) } icon: { Image(icon: action.icon) }
                        }
                        .buttonStyle(.belloSecondary)
                        .disabled(isWorking)
                        .accessibilityIdentifier("appointment.\(action.rawValue)Button")
                    }
                }
            }
            if !layout.secondary.isEmpty { secondaryLinks }
        }
    }

    /// No-show and cancel are the first step of a destructive action (their sheets confirm): the destructive level.
    /// The rest are light actions: links.
    private var secondaryLinks: some View {
        FlowLayout(spacing: Spacing.md, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
            ForEach(layout.secondary, id: \.self) { action in
                Button(role: action.isDestructive ? .destructive : nil) { onAction(action) } label: {
                    Text(action.title)
                }
                .buttonStyle(action.isDestructive ? .belloDestructive : .belloLink)
                .accessibilityIdentifier("appointment.\(action.rawValue)Button")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
