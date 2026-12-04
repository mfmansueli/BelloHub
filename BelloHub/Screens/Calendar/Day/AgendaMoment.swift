//
//  AgendaMoment.swift
//  BelloHub
//

import SwiftUI

/// A stretch of the day on the calendar's line (D166): a visit, a break, a blocked time, free time. `TimelineRow` with
/// the start in its time column, or the whole span in one column at the accessibility sizes. The caller names it for
/// VoiceOver.
struct AgendaMoment<Words: View>: View {
    let start: Date
    /// "09:00 – 10:15".
    let span: String
    let dot: TimelineDot
    var isLast = false
    let formatters: Formatters
    @ViewBuilder let words: Words

    var body: some View {
        let parts = formatters.timeParts(start)
        TimelineRow(day: parts.clock, month: parts.period, date: span, dot: dot, isLast: isLast, isTime: true) {
            words.frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: Spacing.touchTarget, alignment: .top)
        .contentShape(Rectangle())
    }
}

#if DEBUG
#Preview {
    let formatters = Formatters(locale: .current, timeZone: .current, currencyCode: "USD")
    VStack(spacing: 0) {
        AgendaMoment(start: Date(), span: "09:00 – 10:15", dot: .area(.agenda), formatters: formatters) {
            Text(verbatim: "Ana Costa").font(Typography.bodyStrong)
        }
        AgendaMoment(start: Date(), span: "12:00 – 13:00", dot: .quiet, isLast: true, formatters: formatters) {
            Text(verbatim: "Lunch").font(Typography.meta)
        }
    }
    .padding()
    .environment(\.dynamicTypeSize, .accessibility3)
}
#endif
