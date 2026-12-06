//
//  AddChoicesSheet.swift
//  BelloHub
//

import SwiftUI

/// What a section's "+ Add" opens: the things it can add, one row each, in parts with a heading when the section has
/// them (Documents, D188 H2.1). A choice closes the sheet first, then opens its own screen (`AddChoicesPresenter`).
struct AddChoicesSheet: View {
    let title: LocalizedStringKey
    /// Prefix of the sheet's own identifiers; each row has its choice's id.
    let identifier: String
    let groups: [AddChoiceGroup]
    var note: LocalizedStringKey?
    let onChoose: (AddChoice) -> Void
    @Environment(\.dismiss) private var dismiss

    init(
        title: LocalizedStringKey, identifier: String, groups: [AddChoiceGroup], note: LocalizedStringKey? = nil,
        onChoose: @escaping (AddChoice) -> Void
    ) {
        self.title = title
        self.identifier = identifier
        self.groups = groups
        self.note = note
        self.onChoose = onChoose
    }

    init(
        title: LocalizedStringKey, identifier: String, choices: [AddChoice], note: LocalizedStringKey? = nil,
        onChoose: @escaping (AddChoice) -> Void
    ) {
        self.init(
            title: title, identifier: identifier, groups: [AddChoiceGroup(id: "all", choices: choices)], note: note,
            onChoose: onChoose
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        if let title = group.title {
                            SectionHeader(
                                title: title, placement: .inline, identifier: "\(identifier).part.\(group.id)"
                            )
                        }
                        ListCard(dividerInset: Spacing.md) {
                            ForEach(group.choices) { choice in row(choice) }
                        }
                    }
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
