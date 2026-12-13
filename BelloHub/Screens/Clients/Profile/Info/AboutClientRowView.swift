//
//  AboutClientRowView.swift
//  BelloHub
//

import SwiftUI

/// One thing she knows about the client, on About (CV-SO1): what it is in bold (an allergy's word in red), what she
/// noted under it, and a chevron: the whole row opens it.
struct AboutClientRowView: View {
    let row: AboutClientRow
    var isHighlighted = false
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .center, spacing: Spacing.row) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    title
                    value
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .forward).iconFont(14, weight: .semibold).foregroundStyle(Palette.ink3)
                    .accessibilityHidden(true)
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

    private var isAlert: Bool {
        if case .alert = row.value { true } else { false }
    }

    /// In bold a long word ("Empfindlichkeiten") would break at the largest sizes, so the title steps down to the
    /// size where its longest word fits. A field she switched off keeps its chip beside the title in a flow: the
    /// word-fit title answers its longest word as its ideal width, which a flow would place one word per line.
    @ViewBuilder
    private var title: some View {
        if row.isOff {
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
                Text(spoken: row.label, locale: locale)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                StatusChip(label: "clientRecord.about.fieldOff", style: StatusPalette.completed)
            }
        } else {
            WordFitTitle(
                text: row.label, fonts: [Typography.bodyStrong], color: isAlert ? Palette.coralText : Palette.ink,
                isHeader: false
            )
        }
    }

    @ViewBuilder
    private var value: some View {
        switch row.value {
        case .step(let words):
            detail(words, color: isHighlighted ? Palette.roseDeepText : Palette.roseText, strong: true)
        case .alert(let text):
            detail(text)
        case .chips(let entries):
            detail(entries.joined(separator: " · "))
        case .lines(let lines):
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                ForEach(lines) { line in
                    detail(([line.text] + line.notes).joined(separator: " · "), color: row.isOff ? Palette.ink2 : nil)
                }
            }
        }
        if let source = row.source { detail(source) }
    }

    /// Grey under the title; darker on the highlighted row's rose wash, where grey would fade.
    private func detail(_ text: String, color: Color? = nil, strong: Bool = false) -> some View {
        Text(spoken: text, locale: locale)
            .font(strong ? Typography.metaStrong : Typography.meta)
            .foregroundStyle(color ?? (isHighlighted ? Palette.ink : Palette.ink2))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
