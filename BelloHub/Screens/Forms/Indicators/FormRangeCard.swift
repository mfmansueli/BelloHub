//
//  FormRangeCard.swift
//  BelloHub
//

import SwiftUI

/// One range of an indicator: "4–7 points" (or "8 or more points"), - and + to move where it starts (the first always
/// starts at 0), Delete, its name and the text only she sees.
struct FormRangeCard: View {
    @Binding var range: FormRange
    let index: Int
    let ranges: [FormRange]
    /// What to fix, said on the range it is about.
    var warning: LocalizedStringResource?
    let onMove: (Int) -> Void
    let onDelete: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            header {
                bounds
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: Spacing.sm) { buttons }
            }
            InlineTextField(
                text: $range.name, label: Text("formIndicator.range.name"),
                prompt: Text(verbatim: FormsWording.rangeName(FormRange(start: 0), at: index, locale: locale)),
                identifier: "formIndicator.range.\(index + 1).name"
            )
            InlineTextField(
                text: $range.note,
                label: Text(LocalizedStringResource(
                    "formIndicator.range.note.a11y", defaultValue: "Text for range \(index + 1), only you see it"
                )),
                prompt: Text("formIndicator.range.note.prompt"), axis: .vertical,
                identifier: "formIndicator.range.\(index + 1).note"
            )
            if let warning {
                StatusLine(text: Text(warning), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("formIndicator.range.\(index + 1).warning")
            }
        }
        .padding(Spacing.row)
        .belloCard(cornerRadius: Radius.tile)
        // .contain keeps the buttons their own identifiers: on a plain container the card's id would replace them.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formIndicator.range.\(index + 1)")
    }

    /// The buttons go under the words at the accessibility sizes: beside them "Ab 9 Punkten" was cut.
    private var header: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.sm))
    }

    @ViewBuilder private var buttons: some View {
        if index > 0 {
            iconButton(.minus, label: "formIndicator.range.earlier", id: "earlier", enabled: canMove(-1)) {
                onMove(-1)
            }
            iconButton(.plus, label: "formIndicator.range.later", id: "later", enabled: canMove(1)) {
                onMove(1)
            }
        }
        if ranges.count > 1 {
            iconButton(.trash, label: "formIndicator.range.delete", id: "delete", enabled: true, action: onDelete)
        }
    }

    private var bounds: Text {
        FormsWording.rangeBounds(at: index, in: ranges).map { Text($0) } ?? Text(verbatim: "")
    }

    private func canMove(_ delta: Int) -> Bool {
        CustomFormRules.canMoveStart(ofRangeAt: index, by: delta, in: ranges)
    }

    private func iconButton(
        _ icon: Icon, label: LocalizedStringKey, id: String, enabled: Bool, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(icon: icon).iconFont(15, weight: .semibold)
                .frame(width: Spacing.lg, height: Spacing.lg)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
        .disabled(!enabled)
        .accessibilityLabel(Text(label))
        .accessibilityIdentifier("formIndicator.range.\(index + 1).\(id)")
    }
}
