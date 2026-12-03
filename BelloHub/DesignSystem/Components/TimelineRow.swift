//
//  TimelineRow.swift
//  BelloHub
//

import SwiftUI

/// One moment of a timeline (D161): its day and month at the start, the dot of its area on a line that joins the rows,
/// and what happened. The words are the caller's. At the accessibility sizes it is one column: the date, in the area's
/// color, above the words, with a divider under it, because the date column would leave the words no room.
///
/// With no date at all (`init(dot:isLast:content:)`) it is the line of fields of a visit (D163): the dot alone, at
/// every text size, because it takes little room.
///
/// Rows stand in a stack with no spacing between them, so the line is unbroken. VoiceOver reads the date first when the
/// caller combines the row.
struct TimelineRow<Content: View>: View {
    /// "3", and "Dec" under it; nil for a moment with no day.
    let day: String?
    let month: String?
    /// The date in one piece, where it stands on its own line.
    let date: String
    let dot: TimelineDot
    /// The last row of its group: the line ends at its dot.
    var isLast = false
    /// A line of fields or steps has no dates.
    var hasDates = true
    /// `day` is a time of day (Home's line of today): smaller, in a wider column.
    var isTime = false
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var dateWidth: CGFloat = 36
    @ScaledMetric(relativeTo: .body) private var timeWidth: CGFloat = 46

    /// The dot's top, level with the first line of the words.
    @ScaledMetric(relativeTo: .body) private var dotTop: CGFloat = 6

    var body: some View {
        if !hasDates {
            fieldRow
        } else if dynamicTypeSize.isAccessibilitySize {
            oneColumn
        } else {
            columns
        }
    }

    private var fieldRow: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            TimelineMark(dot: dot, metrics: .field, isLast: isLast, dotTop: dotTop)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, isLast ? 0 : Spacing.gutter)
        }
    }

    private var columns: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            VStack(spacing: 0) {
                if let day {
                    Text(verbatim: day).font(isTime ? Typography.bodyStrong : Typography.emphasis)
                        .foregroundStyle(Palette.ink)
                }
                if let month {
                    Text(verbatim: month).font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .frame(minWidth: isTime ? timeWidth : dateWidth)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: date))
            // A visit of the day says its own time; only a date is read here.
            .accessibilityHidden(isTime || date.isEmpty)
            TimelineMark(dot: dot, metrics: .dated, isLast: isLast, dotTop: dotTop)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, Spacing.lg)
        }
    }

    private var oneColumn: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if !date.isEmpty {
                Text(verbatim: date)
                    .font(Typography.metaStrong)
                    .foregroundStyle(dot.color)
            }
            content
            if !isLast {
                Rectangle().fill(Palette.hairline).frame(height: 1).padding(.top, Spacing.row)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Spacing.row)
    }
}

extension TimelineRow {
    /// A row of a line of fields or steps: no date, only its dot.
    init(dot: TimelineDot, isLast: Bool = false, @ViewBuilder content: () -> Content) {
        self.init(day: nil, month: nil, date: "", dot: dot, isLast: isLast, hasDates: false, content: content)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        TimelineRow(day: "3", month: "Dec", date: "3 Dec", dot: .area(.clients)) {
            Text(verbatim: "Lash lifting").font(Typography.bodyStrong)
            Text(verbatim: "90 min, two photos").font(Typography.meta)
        }
        TimelineRow(day: "8", month: "Nov", date: "8 Nov", dot: .alert) {
            Text(verbatim: "Reaction").font(Typography.bodyStrong)
        }
        TimelineRow(day: nil, month: nil, date: "", dot: .hollow, isLast: true) {
            Text(verbatim: "Written that day").font(Typography.bodyStrong)
        }
    }
    .padding()
    .background(Palette.bg)
}
#endif
