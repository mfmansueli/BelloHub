//
//  AppointmentActionsSection.swift
//  BelloHub
//

import SwiftUI

/// The visit's other actions, under its content, in the order `AppointmentActionRules` gives (9C): the safe ones as
/// rows of one card with their icon tile, then No-show and Cancel as red words, since their sheets confirm a
/// destructive step. The main action is not here: `AppointmentPrimaryBar` pins it to the bottom. It decides nothing:
/// it draws the layout it is given and reports the tap.
struct AppointmentActionsSection: View {
    let layout: AppointmentActionLayout
    let isWorking: Bool
    let onAction: (AppointmentAction) -> Void

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if !safe.isEmpty {
                ListCard {
                    ForEach(safe, id: \.self) { action in
                        button(action) {
                            SettingsRow(
                                icon: action.icon, area: action.area, title: Text(action.title),
                                showsChevron: action.opensSomething
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            VStack(spacing: 0) {
                ForEach(destructive, id: \.self) { action in
                    button(action) { Text(action.title) }.buttonStyle(.belloTertiary)
                }
            }
        }
        .disabled(isWorking)
    }

    private func button(_ action: AppointmentAction, @ViewBuilder label: () -> some View) -> some View {
        Button(role: action.isDestructive ? .destructive : nil, action: { onAction(action) }, label: label)
            .accessibilityIdentifier("appointment.\(action.rawValue)Button")
    }

    /// The quick ones first, then the rest.
    private var safe: [AppointmentAction] {
        layout.quick + layout.secondary.filter { !$0.isDestructive }
    }

    private var destructive: [AppointmentAction] { layout.secondary.filter(\.isDestructive) }
}
