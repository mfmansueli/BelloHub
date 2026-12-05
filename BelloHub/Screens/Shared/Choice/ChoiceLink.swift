//
//  ChoiceLink.swift
//  BelloHub
//

import SwiftUI

/// A choice among many, or among her own growing data (D108): one `ChoiceRow` that pushes `destination` (usually a
/// `ChoiceListView`) on the stack it sits in, a sheet's own stack included. VoiceOver reads "Client, Maria Silva,
/// button": the title, then the choice as shown, the words Voice Control answers to (WCAG 2.5.3).
struct ChoiceLink<Leading: View, Destination: View>: View {
    let title: LocalizedStringResource
    let value: String?
    var placeholder = LocalizedStringResource("choice.choose", defaultValue: "Choose")
    let identifier: String
    /// Inside a native `Form` or `List`, which draws the chevron and the insets (`ChoiceRow.isListRow`).
    var isListRow = false
    /// Off inside a card that already pads its content (`ChoiceRow.padsEdges`).
    var padsEdges = true
    @ViewBuilder var leading: Leading
    @ViewBuilder var destination: Destination

    @Environment(\.locale) private var locale

    var body: some View {
        Group {
            // In a Form the system style keeps its disclosure chevron and row highlight; elsewhere the row is plain.
            if isListRow {
                link
            } else {
                link.buttonStyle(.belloRow)
            }
        }
        .accessibilityLabel(Text(verbatim: SpokenLabel.join(
            [title.resolved(in: locale), value ?? placeholder.resolved(in: locale)], locale: locale
        )))
        .accessibilityIdentifier(identifier)
    }

    private var link: some View {
        NavigationLink {
            destination
        } label: {
            ChoiceRow(
                title: title, value: value, placeholder: placeholder, isListRow: isListRow, padsEdges: padsEdges
            ) { leading }
        }
    }
}

extension ChoiceLink where Leading == EmptyView {
    init(
        title: LocalizedStringResource, value: String?, placeholder: LocalizedStringResource? = nil,
        identifier: String, isListRow: Bool = false, padsEdges: Bool = true,
        @ViewBuilder destination: () -> Destination
    ) {
        self.init(
            title: title, value: value, identifier: identifier, isListRow: isListRow, padsEdges: padsEdges,
            leading: { EmptyView() }, destination: destination
        )
        if let placeholder { self.placeholder = placeholder }
    }
}
