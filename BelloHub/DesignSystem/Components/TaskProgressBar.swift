//
//  TaskProgressBar.swift
//  BelloHub
//

import SwiftUI

/// How far a long task is, as a share of it (form import fidelity, C10): what it is doing ("Reading page 4 of 13"),
/// the whole percent, a determinate bar, and an optional Stop. Shown above the screen's main button, never instead of
/// it, so the next step stays where it was. A spinner says nothing about time; this says how much is left. Under
/// Reduce Motion the bar jumps to each value instead of sliding. The bar is spoken as one element (the step, then the
/// percent); Stop is its own button.
struct TaskProgressBar: View {
    let label: Text
    /// 0...1; clamped, and never shown as 100% before it is done.
    let fraction: Double
    var stopLabel: Text?
    var onStop: (() -> Void)?
    /// The bar's accessibility identifier; Stop's is the same with ".stop". Set here, not on the view from outside,
    /// where it would cover Stop's own.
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
            bar
            if let onStop, let stopLabel {
                Button(action: onStop) { stopLabel }
                    .buttonStyle(.belloQuietLink)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .accessibilityIdentifier(identifier.map { $0 + ".stop" } ?? "")
            }
        }
    }

    private var bar: some View {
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
        TaskProgressBar(label: Text(verbatim: "Checking with Apple Intelligence"), fraction: 0.8,
                        stopLabel: Text(verbatim: "Stop"), onStop: {})
    }
    .padding()
}
#endif
