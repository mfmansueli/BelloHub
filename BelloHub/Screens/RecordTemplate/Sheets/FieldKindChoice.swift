//
//  FieldKindChoice.swift
//  BelloHub
//

import SwiftUI

/// "Tipo de resposta" in the field editor, as the list with a check the visit form uses (D167): all five stay visible,
/// so she sees the choice at once (a menu hid them). Once the field exists it only says its kind, with the note why
/// (8G).
struct FieldKindChoice: View {
    @Binding var draft: RecordFieldDraft
    let isNew: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if isNew {
                list
            } else {
                ReadOnlyField(
                    title: "fieldEditor.kind", value: Text(spoken: draft.kind.title, locale: locale),
                    identifier: "fieldEditor.kindValue"
                )
                Text("fieldEditor.kind.locked").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    private var list: some View {
        OptionCheckList(
            title: Text("fieldEditor.kind"), options: RecordFieldKind.allCases.map(\.rawValue),
            isSelected: { draft.kind.rawValue == $0 },
            label: { RecordFieldKind(rawValue: $0)?.title.resolved(in: locale) ?? "" },
            identifier: { "fieldEditor.kind.\($0)" },
            onTap: choose
        )
        // `.contain` keeps each option's own identifier: on a plain container the id would replace theirs.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("fieldEditor.kindPicker")
    }

    /// Always one kind: tapping the chosen one changes nothing.
    private func choose(_ raw: String) {
        guard let kind = RecordFieldKind(rawValue: raw), kind != draft.kind else { return }
        draft.choose(kind)
    }
}

#Preview {
    @Previewable @State var draft = RecordFieldDraft(newIn: .visit)
    VStack(alignment: .leading, spacing: Spacing.lg) {
        FieldKindChoice(draft: $draft, isNew: true)
        FieldKindChoice(draft: $draft, isNew: false)
    }
    .padding()
    .background(Palette.bg)
}
