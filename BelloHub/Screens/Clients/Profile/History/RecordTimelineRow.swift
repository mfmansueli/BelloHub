//
//  RecordTimelineRow.swift
//  BelloHub
//

import SwiftUI

/// How every line of a client's History reads (H1): her day and the dot of its area on the timeline, what it is in
/// bold, and under it what it says, all of it, never cut. A line that opens something is one button.
struct RecordTimelineRow<Details: View, Badges: View>: View {
    /// Nil for a line with no day (a health form that says none).
    let date: Date?
    let dot: TimelineDot
    /// The service, the form, or what it is when it has no name of its own.
    let title: String
    var titleColor = Palette.ink
    let formatters: Formatters
    let now: Date
    var isLast = false
    let identifier: String
    var hint: LocalizedStringKey?
    /// What VoiceOver reads; nil reads the words of the row, the day first.
    var label: Text?
    /// Nil: the line opens nothing.
    let onOpen: (() -> Void)?
    @ViewBuilder let details: Details
    @ViewBuilder let badges: Badges
    @Environment(\.locale) private var locale

    var body: some View {
        if let onOpen {
            Button(action: onOpen) { content }
                .buttonStyle(.belloRow)
                .accessibilityElement(children: .combine)
                .modifier(SpokenRow(label: label))
                .accessibilityHint(hint.map { Text($0) } ?? Text(verbatim: ""))
                .accessibilityIdentifier(identifier)
        } else {
            content
                .accessibilityElement(children: .combine)
                .modifier(SpokenRow(label: label))
                .accessibilityIdentifier(identifier)
        }
    }

    private var content: some View {
        TimelineRow(
            day: date.map(formatters.dayNumber), month: date.map(formatters.monthShort),
            date: date.map { formatters.recentDate($0, now: now) } ?? "", dot: dot, isLast: isLast
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(spoken: title, locale: locale)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(titleColor)
                Group { details }
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                FlowLayout { badges }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: Spacing.touchTarget, alignment: .top)
        .contentShape(Rectangle())
    }

    private struct SpokenRow: ViewModifier {
        let label: Text?

        func body(content: Content) -> some View {
            if let label { content.accessibilityLabel(label) } else { content }
        }
    }
}

#if DEBUG
#Preview {
    let formatters = Formatters(locale: Locale(identifier: "pt_BR"), timeZone: .current, currencyCode: "BRL")
    VStack(spacing: 0) {
        RecordTimelineRow(
            date: .now, dot: .area(.clients), title: "Limpeza de pele profunda", formatters: formatters, now: .now,
            identifier: "preview.visit", onOpen: {},
            details: { Text(verbatim: "Ácido mandélico, Niacinamida") }, badges: {}
        )
        RecordTimelineRow(
            date: .now, dot: .quiet, title: "Glow Facial", titleColor: Palette.ink2, formatters: formatters, now: .now,
            isLast: true, identifier: "preview.notHeld", onOpen: nil, details: { Text(verbatim: "Falta") }, badges: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
