//
//  SavedStepRow.swift
//  BelloHub
//

import SwiftUI

/// One row of "Next steps" on the Saved step (the approved prototype): a tinted icon, what it does, a line under it
/// and a chevron; a check once done (the reminder she already set). The whole row is the button, at glove size.
struct SavedStepRow: View {
    let icon: Icon
    let tint: IconTile.Tint
    let title: Text
    var subtitle: Text?
    let identifier: String
    var isDone = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ListRowContent(title: title, accessories: isDone ? [.check] : [.chevron]) {
                IconTile(icon: icon, tint: tint)
            } details: {
                if let subtitle { subtitle }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .disabled(isDone)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        SavedStepRow(icon: .calendar, tint: .peach, title: Text(verbatim: "Agendar retorno"),
                     subtitle: Text(verbatim: "Em 4 semanas · 27 dez"), identifier: "preview.book") {}
        SavedStepRow(icon: .bell, tint: .peach, title: Text(verbatim: "Lembrar amanhã de falar com Marina"),
                     identifier: "preview.remind", isDone: true) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
