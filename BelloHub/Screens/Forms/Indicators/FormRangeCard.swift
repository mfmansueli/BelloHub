//
//  FormRangeCard.swift
//  BelloHub
//

import SwiftUI

/// One range of an indicator: "4–7 points" with the stepper that moves where it starts (the first always starts at 0,
/// so its stepper moves where it ends), and its name and the text only she sees, edited in place. Delete is in the
/// span's menu and among the card's accessibility actions.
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

    private var number: Int { index + 1 }
    private var canDelete: Bool { ranges.count > 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header {
                bounds
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                    .contentShape(Rectangle())
                    // On the span alone: a long press on the words under it places the cursor.
                    .contextMenu { if canDelete { deleteButton } }
                    .accessibilityAddTraits(.isHeader)
                if ranges.count > 1 { stepper }
            }
            InlineTextField(
                text: $range.name, label: Text("formIndicator.range.name"),
                prompt: Text(verbatim: FormsWording.rangeName(FormRange(start: 0), at: index, locale: locale)),
                style: .plain, font: Typography.bodyStrong, identifier: "formIndicator.range.\(number).name"
            )
            note
            if let warning {
                StatusLine(text: Text(warning), icon: .alert, tone: .warning)
                    .padding(.vertical, Spacing.xs)
                    .accessibilityIdentifier("formIndicator.range.\(number).warning")
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.xs)
        .belloCard(cornerRadius: Radius.tile)
        .overlay {
            if warning != nil {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .strokeBorder(Palette.amberText, lineWidth: 1.5)
            }
        }
        // .contain keeps the fields their own identifiers: on a plain container the card's id would replace them.
        .accessibilityElement(children: .contain)
        .accessibilityActions { if canDelete { deleteButton } }
        .accessibilityIdentifier("formIndicator.range.\(number)")
    }

    // MARK: - Parts

    /// The stepper goes under the words at the accessibility sizes: beside it "Ab 9 Punkten" was cut.
    private var header: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.sm))
    }

    private var stepper: some View {
        Stepper(
            label: { bounds }, onIncrement: canMove(1) ? { onMove(1) } : nil,
            onDecrement: canMove(-1) ? { onMove(-1) } : nil
        )
        .labelsHidden()
        .fixedSize()
        .accessibilityIdentifier("formIndicator.range.\(number).start")
    }

    private var note: some View {
        header {
            Text("formIndicator.range.note.label")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            InlineTextField(
                text: $range.note,
                label: Text(LocalizedStringResource(
                    "formIndicator.range.note.a11y", defaultValue: "Text for range \(number), only you see it"
                )),
                prompt: Text("formIndicator.range.note.prompt"), style: .plain, font: Typography.meta,
                identifier: "formIndicator.range.\(number).note"
            )
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive, action: onDelete) {
            Label { Text("formIndicator.range.delete") } icon: { Image(icon: .trash) }
        }
        .accessibilityIdentifier("formIndicator.range.\(number).delete")
    }

    private var bounds: Text {
        FormsWording.rangeBounds(at: index, in: ranges).map { Text($0) } ?? Text(verbatim: "")
    }

    private func canMove(_ delta: Int) -> Bool {
        CustomFormRules.canMoveStart(ofRangeAt: CustomFormRules.movableStart(ofRangeAt: index), by: delta, in: ranges)
    }
}
