//
//  VisitChangeRow.swift
//  BelloHub
//

import SwiftUI

/// One row of the visit's top card (the approved prototype, 2026-11-30): a tinted icon, what it is (the service, the
/// plan), a line under it, and "Change" at the end, which opens the sheet that changes it. "Change" shares the line
/// only while both fit whole; otherwise it goes under the words (`LabelValueLayout`, ROW-1), so a long German service
/// name never squeezes it into syllables. The whole row is the button, at the flow's glove size.
struct VisitChangeRow: View {
    let icon: Icon
    var tint = IconTile.Tint.rose
    let title: String
    let subtitle: String?
    /// False on a locked record: the row only reads.
    var canChange = true
    let identifier: String
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: Spacing.row) {
                if !dynamicTypeSize.isAccessibilitySize { IconTile(icon: icon, tint: tint) }
                LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: title)
                            .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if let subtitle {
                            Text(verbatim: subtitle)
                                .font(Typography.meta).foregroundStyle(Palette.ink2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if canChange {
                        Text("visitForm.change").font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                            .fixedSize()
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .disabled(!canChange)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: [title, subtitle].compactMap { $0 }.joined(separator: ", ")))
        .accessibilityHint(canChange ? Text("visitForm.change") : Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        VisitChangeRow(icon: .scissors, title: "Limpeza de pele profunda",
                       subtitle: "Hoje, 16:00 · agendamento das 16:00", identifier: "preview.service") {}
        VisitChangeRow(icon: .layers, tint: .peach, title: "Limpeza mensal", subtitle: "Sessão 3 de 6",
                       identifier: "preview.plan") {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
