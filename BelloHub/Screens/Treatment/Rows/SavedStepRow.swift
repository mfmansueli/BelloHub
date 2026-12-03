//
//  SavedStepRow.swift
//  BelloHub
//

import SwiftUI

/// One row of "Next steps" on the Saved step (the approved prototype): a tinted icon, what it does, a line under it
/// and a chevron; a check once done (the reminder she already set). Under the words it can show what the step is about
/// (the post's two photos). The whole row is the button, at glove size.
struct SavedStepRow<Pictures: View>: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    var subtitle: Text?
    let identifier: String
    var isDone = false
    let action: () -> Void
    @ViewBuilder let pictures: Pictures

    var body: some View {
        Button(action: action) {
            ListRowContent(title: title, accessories: isDone ? [.check] : [.chevron]) {
                IconTile(icon: icon, area: area)
            } details: {
                if let subtitle { subtitle }
            } badges: {
                pictures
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

extension SavedStepRow where Pictures == EmptyView {
    init(
        icon: Icon, area: IconTile.Area, title: Text, subtitle: Text? = nil, identifier: String, isDone: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(
            icon: icon, area: area, title: title, subtitle: subtitle, identifier: identifier, isDone: isDone,
            action: action, pictures: { EmptyView() }
        )
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        SavedStepRow(icon: .calendar, area: .agenda, title: Text(verbatim: "Agendar retorno"),
                     subtitle: Text(verbatim: "Em 4 semanas · 27 dez"), identifier: "preview.book") {}
        SavedStepRow(icon: .bell, area: .messages, title: Text(verbatim: "Lembrar amanhã de falar com Marina"),
                     identifier: "preview.remind", isDone: true) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
