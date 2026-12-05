//
//  AddChoicesSheet.swift
//  BelloHub
//

import SwiftUI

/// What a section's "+ Add" opens: the things it can add, one row each. A choice closes the sheet first, then opens its
/// own screen (`AddChoicesPresenter`).
struct AddChoicesSheet: View {
    let title: LocalizedStringKey
    /// Prefix of the sheet's own identifiers; each row has its choice's id.
    let identifier: String
    let choices: [AddChoice]
    var note: LocalizedStringKey?
    let onChoose: (AddChoice) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(choices) { choice in row(choice) }
                }
                if let note {
                    FooterNote(text: note, icon: nil)
                        .padding(.horizontal, Spacing.xs)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .pinnedHeader {
            SheetHeader(
                title: title, closeLabel: "common.close", closeIdentifier: "\(identifier).close",
                onClose: { dismiss() }
            )
        }
        .fitsSheetToContent()
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("\(identifier).sheet")
    }

    private func row(_ choice: AddChoice) -> some View {
        Button {
            onChoose(choice)
            dismiss()
        } label: {
            ListRowContent(title: choice.title, accessories: [.icon(.plus, Palette.roseText)]) {
                if let picture = choice.picture { IconTile(icon: picture.icon, area: picture.area) }
            } details: {
                choice.detail
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(choice.id)
    }
}

#if DEBUG
#Preview {
    AddChoicesSheet(
        title: "clientRecord.documents.add.title", identifier: "preview",
        choices: [
            AddChoice(
                id: "form", title: Text("clientRecord.documents.sendForm"),
                detail: Text("clientRecord.documents.add.form.detail"),
                picture: .init(icon: .send, area: .forms), perform: {}
            )
        ],
        onChoose: { _ in }
    )
}
#endif
