//
//  AboutClientRowView.swift
//  BelloHub
//

import SwiftUI

/// One thing she knows about the client, on About: the question small above, the answer under it, the width of the
/// card. The whole row is the button.
struct AboutClientRowView: View {
    let row: AboutClientRow
    var isHighlighted = false
    let onOpen: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                label
                value
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(row.hint.map { Text($0) } ?? Text(verbatim: ""))
        .accessibilityIdentifier("clientProfile.knowledge.\(row.id)")
        .background { if isHighlighted { Rectangle().fill(Palette.roseWash) } }
        .id(row.scrollID)
    }

    private var label: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
            Text(spoken: row.source.map { "\(row.label) · \($0)" } ?? row.label, locale: locale)
                .font(Typography.meta)
                .foregroundStyle(isHighlighted ? Palette.ink : Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            if row.isOff { StatusChip(label: "clientRecord.about.fieldOff", style: StatusPalette.completed) }
        }
    }

    @ViewBuilder
    private var value: some View {
        switch row.value {
        case .step(let words):
            strong(words, color: isHighlighted ? Palette.roseDeepText : Palette.roseText)
        case .alert(let text):
            alertLayout {
                Image(icon: .alert)
                    .font(Typography.calloutStrong)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityHidden(true)
                strong(text, color: Palette.coralText)
            }
        case .chips(let entries):
            FlowLayout {
                ForEach(entries, id: \.self) { AboutEntryChip(text: $0) }
            }
            .padding(.top, Spacing.xxs)
        case .lines(let lines):
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ForEach(lines) { line in lineView(line) }
            }
        }
    }

    /// The mark goes above the words at the accessibility sizes, so an allergy keeps the row's whole width.
    private var alertLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.sm))
    }

    private func strong(_ text: String, color: Color) -> some View {
        Text(spoken: text, locale: locale)
            .font(Typography.calloutStrong)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lineView(_ line: AboutClientRow.Line) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            strong(line.text, color: row.isOff ? Palette.ink2 : Palette.ink)
            ForEach(line.notes, id: \.self) { note in
                Text(spoken: note, locale: locale)
                    .font(Typography.footnote)
                    .foregroundStyle(isHighlighted ? Palette.ink : Palette.ink2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        AboutClientRowView(
            row: AboutClientRow(
                id: "allergies", label: "Alergias", value: .alert("Látex"), target: .list(.allergies)
            ),
            onOpen: {}
        )
        AboutClientRowView(
            row: AboutClientRow(
                id: "preferences", label: "Preferências", value: .chips(["Curvatura C", "Música baixa"]),
                target: .list(.allergies)
            ),
            isHighlighted: true, onOpen: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
