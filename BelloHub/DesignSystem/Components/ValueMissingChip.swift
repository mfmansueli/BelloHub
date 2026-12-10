//
//  ValueMissingChip.swift
//  BelloHub
//

import SwiftUI

/// The amber "No price" chip (D256, canvas `servicos-editor-2026-12`): a service, an option or a readiness row that
/// still waits for the value its price mode shows. One chip everywhere the same thing appears (Services, the editor,
/// Booking page's "Before going online"). Amber, never coral: it is unfinished, not broken (coral is errors and
/// expired). The symbol always leads, so color is never the only signal, and the edge (`Palette.amberEdge`) gives the
/// chip its shape on a dark row, where the fill alone stands at 1.4:1. Text `amberText` on `amberBg` and the edge are
/// measured by `PaletteContrastTests` in light, dark and Increase Contrast.
struct ValueMissingChip: View {
    var body: some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            Image(icon: .attention)
                .font(Typography.caption)
                .accessibilityHidden(true)
            Text("valueMissing.chip")
                .font(Typography.caption)
        }
        .foregroundStyle(Palette.amberText)
        .padding(.horizontal, Spacing.row)
        .frame(minHeight: 26)
        .background(Palette.amberBg, in: Capsule())
        .overlay { Capsule().strokeBorder(Palette.amberEdge, lineWidth: 1) }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ValueMissingChip()
        ValueMissingChip().environment(\.colorScheme, .dark)
    }
    .padding()
    .background(Palette.surface)
}
