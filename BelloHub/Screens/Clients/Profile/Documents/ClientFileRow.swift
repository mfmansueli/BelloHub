//
//  ClientFileRow.swift
//  BelloHub
//

import SwiftUI

/// One file of the client (D188 H2.5): its name (her label, else the file's), the day, and "From the client" when it
/// came through a link; "To see" while she has not opened one the client sent. One element for VoiceOver.
struct ClientFileRow: View {
    let file: ClientFile
    let formatters: Formatters
    let identifier: String
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: title), titleWords: title, accessories: [.chevron]) {
                IconTile(icon: ClientDocumentKind.file.icon, area: .forms)
            } details: {
                Text(spoken: detail, locale: locale)
            } badges: {
                if file.isNew { StatusChip(label: "clientRecord.timeline.toSee", style: StatusPalette.pending) }
                if file.fromClient {
                    StatusChip(label: "clientRecord.documents.fromClient", style: StatusPalette.completed)
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.documents.file.openHint"))
        .accessibilityIdentifier(identifier)
    }

    private var title: String {
        ClientFileRules.displayName(file)
            ?? LocalizedStringResource("clientRecord.documents.file").resolved(in: locale)
    }

    /// "File · Nov 20".
    private var detail: String {
        let date = BidiIsolate.wrap(formatters.shortDate(file.createdAt))
        return LocalizedStringResource("clientRecord.documents.file.detail", defaultValue: "File · \(date)")
            .resolved(in: locale)
    }
}
