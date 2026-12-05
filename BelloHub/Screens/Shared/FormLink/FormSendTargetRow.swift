//
//  FormSendTargetRow.swift
//  BelloHub
//

import SwiftUI

/// One row of the send sheet's card (D163, F4): what it is, its value and Change at its end.
struct FormSendTargetRow<Leading: View>: View {
    let label: LocalizedStringKey
    let value: String
    var details: String?
    var needsPro = false
    let identifier: String
    let hint: LocalizedStringKey
    let action: () -> Void
    @ViewBuilder let leading: Leading

    var body: some View {
        Button(action: action) {
            RowWithEnd(title: value, leadingWidth: IconTile.side + Spacing.row) {
                ListRowContent(title: Text(verbatim: value)) {
                    leading
                } details: {
                    Text(label)
                    if let details { Text(verbatim: details) }
                } badges: {
                    if needsPro { LabelBadge(text: Text("formSend.pro"), icon: .lock) }
                }
            } end: {
                Text("formRemember.change")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.roseText)
            }
            .padding(Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text(hint))
        .accessibilityIdentifier(identifier)
    }
}
