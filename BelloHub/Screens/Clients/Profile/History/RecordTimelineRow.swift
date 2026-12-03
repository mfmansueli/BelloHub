//
//  RecordTimelineRow.swift
//  BelloHub
//

import SwiftUI

/// How every line of a client's History reads (14B): the kind's tile, the day and the word for what it is in bold, and
/// under them what it is about, all of it, never cut. A line that opens something is one button.
struct RecordTimelineRow<Details: View, Badges: View>: View {
    let icon: Icon
    let area: IconTile.Area
    /// "Dec 2 · Visit".
    let heading: String
    var headingColor = Palette.ink
    let identifier: String
    var hint: LocalizedStringKey?
    /// What VoiceOver reads; nil reads the words of the row.
    var label: Text?
    /// Nil: the line opens nothing.
    let onOpen: (() -> Void)?
    @ViewBuilder let details: Details
    @ViewBuilder let badges: Badges

    var body: some View {
        if let onOpen {
            Button(action: onOpen) { content }
                .buttonStyle(.belloRow)
                .accessibilityElement(children: .combine)
                .modifier(SpokenRow(label: label))
                .accessibilityHint(hint.map { Text($0) } ?? Text(verbatim: ""))
                .accessibilityIdentifier(identifier)
        } else {
            content
                .accessibilityElement(children: .combine)
                .modifier(SpokenRow(label: label))
                .accessibilityIdentifier(identifier)
        }
    }

    private var content: some View {
        ListRowContent(
            title: Text(verbatim: heading), titleColor: headingColor, accessories: onOpen == nil ? [] : [.chevron],
            leading: { IconTile(icon: icon, area: area) }, details: { details }, badges: { badges }
        )
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    private struct SpokenRow: ViewModifier {
        let label: Text?

        func body(content: Content) -> some View {
            if let label { content.accessibilityLabel(label) } else { content }
        }
    }
}

#Preview {
    ListCard {
        RecordTimelineRow(
            icon: .calendar, area: .clients, heading: "2 de dez. · Atendimento", identifier: "preview.visit",
            onOpen: {},
            details: {
                Text(verbatim: "Limpeza de pele profunda")
                Text(verbatim: "Ácido mandélico, Niacinamida · Leve ardência")
            }, badges: {}
        )
        RecordTimelineRow(
            icon: .close, area: .agenda, heading: "12 de nov. · Falta", headingColor: Palette.neutralText,
            identifier: "preview.notHeld", onOpen: nil, details: { Text(verbatim: "Glow Facial") }, badges: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
