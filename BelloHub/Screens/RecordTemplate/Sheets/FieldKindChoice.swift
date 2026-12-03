//
//  FieldKindChoice.swift
//  BelloHub
//

import SwiftUI

/// "Tipo de resposta" in the field editor, as chips: all five stay visible, so she sees the choice at once (a menu hid
/// them). Once the field exists it only says its kind, with the note why (8G).
struct FieldKindChoice: View {
    @Binding var draft: RecordFieldDraft
    let isNew: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if isNew {
                chips
            } else {
                ReadOnlyField(
                    title: "fieldEditor.kind", value: Text(spoken: draft.kind.title, locale: locale),
                    identifier: "fieldEditor.kindValue"
                )
                Text("fieldEditor.kind.locked").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    @ViewBuilder
    private var chips: some View {
        Text("fieldEditor.kind").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            .accessibilityAddTraits(.isHeader)
        FlowLayout {
            ForEach(RecordFieldKind.allCases) { kind in
                Button { draft.choose(kind) } label: { Text(spoken: kind.title, locale: locale) }
                    .buttonStyle(.belloChip(selected: draft.kind == kind))
                    .accessibilityAddTraits(draft.kind == kind ? .isSelected : [])
                    .accessibilityIdentifier("fieldEditor.kind.\(kind.rawValue)")
            }
        }
        // `.contain` keeps each chip's own identifier: on a plain container the id would replace theirs.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("fieldEditor.kindPicker")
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
