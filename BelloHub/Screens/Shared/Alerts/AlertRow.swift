//
//  AlertRow.swift
//  BelloHub
//

import SwiftUI

/// One alert, a row of an `AlertListCard` (D166): the tile in its area's color, a title and a sentence. An alert that
/// only opens something is itself the button, with a chevron (`opening`); the word its button had is the VoiceOver
/// hint. An alert that asks for a decision keeps its buttons under the words, each with its own identifier.
struct AlertRow<Controls: View>: View {
    let icon: Icon
    /// The area the alert is about (D158); what is wrong or urgent is in its words.
    let area: IconTile.Area
    let title: Text
    let message: Text
    /// On the words, or on the row when it is the button: the controls keep their own identifiers.
    let identifier: String
    var opening: AlertRowOpening?
    @ViewBuilder var controls: Controls

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            words
                // A stop of the "Waiting for you" rotor when the screen lists it there (`AlertsRotorEntries`).
                .rotorStop(identifier)
            controls
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var words: some View {
        if let opening {
            Group {
                switch opening.action {
                case .route(let route, let onOpen):
                    NavigationLink(value: route) { content }
                        .simultaneousGesture(TapGesture().onEnded { onOpen?() })
                case .perform(let action):
                    Button(action: action) { content }
                }
            }
            .buttonStyle(.belloRow)
            .accessibilityHint(opening.hint)
            .accessibilityIdentifier(identifier)
        } else {
            content
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(identifier)
        }
    }

    private var content: some View {
        ListRowContent(title: title, accessories: opening == nil ? [] : [.chevron]) {
            IconTile(icon: icon, area: area)
        } details: {
            message
        }
        .frame(minHeight: Spacing.touchTarget)
        .contentShape(Rectangle())
    }
}

extension AlertRow where Controls == EmptyView {
    init(
        icon: Icon, area: IconTile.Area, title: Text, message: Text, identifier: String, opening: AlertRowOpening
    ) {
        self.init(
            icon: icon, area: area, title: title, message: message, identifier: identifier, opening: opening,
            controls: { EmptyView() }
        )
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        ListCard(dividerInset: 72) {
            AlertRow(
                icon: .calendar, area: .agenda, title: Text(verbatim: "Booking request"),
                message: Text(verbatim: "Ana Costa asks for Friday, October 2, 15:00."), identifier: "preview.request",
                opening: .route(.waitlist, hint: Text(verbatim: "Review"))
            )
            AlertRow(
                icon: .clock, area: .agenda, title: Text(verbatim: "Beatriz Lima"),
                message: Text(verbatim: "Glow · today, 10:00. Still marked as booked."), identifier: "preview.close"
            ) {
                Button {} label: { Text(verbatim: "Mark as completed") }.buttonStyle(.belloSecondary)
            }
        }
        .padding()
        .background(MistBackdrop())
    }
}
#endif
