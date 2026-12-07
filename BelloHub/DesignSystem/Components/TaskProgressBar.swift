//
//  TaskProgressBar.swift
//  BelloHub
//

import SwiftUI

/// How far a long task is, as a share of it (form import fidelity, C10): what it is doing ("Reading page 4 of 13"),
/// the whole percent and a determinate bar. Shown directly above the screen's main button in its bottom bar, never in a
/// panel of its own; while the task can be stopped, that button is the Stop (one primary action per screen), so the
/// bar has no button. A spinner says nothing about time; this says how much is left. Under Reduce Motion the bar jumps
/// to each value instead of sliding. Spoken as one element: the step, then the percent.
struct TaskProgressBar: View {
    let label: Text
    /// 0...1; clamped, and never shown as 100% before it is done.
    let fraction: Double
    var identifier: String?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.locale) private var locale

    private var clamped: Double { min(max(fraction, 0), 1) }

    /// Whole percent, rounded down, in her language's digits ("31 %", "٣١٪").
    private var percent: String {
        ((clamped * 100).rounded(.down) / 100).formatted(.percent.precision(.fractionLength(0)).locale(locale))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                label
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(verbatim: percent)
                    .font(Typography.footnote)
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
            }
            ProgressView(value: clamped)
                .tint(Palette.accent)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: clamped)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(Text(verbatim: percent))
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier(identifier ?? "")
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.lg) {
        TaskProgressBar(label: Text(verbatim: "Reading page 4 of 13"), fraction: 0.31)
        TaskProgressBar(label: Text(verbatim: "Checking with Apple Intelligence"), fraction: 0.8)
        Button(action: {}) { Text(verbatim: "Stop") }
            .buttonStyle(.belloPrimary)
    }
    .padding()
}
#endif
