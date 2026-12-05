//
//  RecordTimelineSection.swift
//  BelloHub
//

import SwiftUI

/// "History" as one timeline (H1): photos still without a visit, then every line under its month, what changed in About
/// among them (board 7G), newest first, or the new ones first when she came from the "Para ver" line. Her next booking
/// leads it (H3). One Filter menu, at the end of the first header, shows one kind only.
struct RecordTimelineSection: View {
    let items: [RecordTimelineItem]
    /// Her next booking, the first line.
    var next: Appointment?
    let unlinkedPhotos: [Photo]
    @Binding var filter: RecordTimelineFilter
    let newFirst: Bool
    let formatters: Formatters
    let now: Date
    let actions: RecordTimelineActions
    let loadThumbnail: (Photo) async -> Data?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if items.isEmpty && unlinkedPhotos.isEmpty && next == nil {
                EmptyState(
                    icon: .history, title: "clientRecord.history.empty.title",
                    message: "clientRecord.history.empty.message"
                )
                .accessibilityIdentifier("clientRecord.history.empty")
                .emptyRecordPart()
            } else {
                if !unlinkedPhotos.isEmpty {
                    UnlinkedPhotosCard(photos: unlinkedPhotos, loadThumbnail: loadThumbnail,
                                       onOrganize: actions.organizePhotos)
                }
                lines
            }
        }
        // A container, so the identifier names the section and leaves the cards inside it their own.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.history")
        .lazyRotor(
            "clientRecord.section.history", entries: rotorLines, label: \.label, isOffered: !shown.isEmpty,
            locale: formatters.locale
        )
    }

    // MARK: - Sections

    private var filterMenu: some View {
        FilterMenu(
            selection: $filter, all: .all, options: RecordTimelineFilter.allCases.filter { $0 != .all },
            label: { Text($0.title) }, identifier: "clientRecord.timeline.filters",
            optionIdentifier: { "clientRecord.timeline.filter.\($0.rawValue)" }
        )
    }

    @ViewBuilder
    private var lines: some View {
        let groups = groups
        if groups.isEmpty, !items.isEmpty {
            SectionHeader(
                title: Text("clientRecord.section.history"), trailing: .control(AnyView(filterMenu)), placement: .inline
            )
            Text("clientRecord.timeline.noneOfKind")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.lg)
                .accessibilityIdentifier("clientRecord.timeline.noneOfKind")
        } else {
            // No spacing, so the timeline is unbroken.
            stack(isLong: RecordTimelineGroup.isLong(groups)) {
                ForEach(groups) { group in
                    header(group, isFirst: group.id == groups.first?.id)
                    if let next = group.next {
                        NextBookingRow(
                            appointment: next, formatters: formatters, now: now, isLast: group.items.isEmpty
                        )
                    }
                    ForEach(group.items) { item in
                        line(item, isLast: item.id == group.items.last?.id)
                    }
                }
            }
        }
    }

    /// Lazy only for a long History (`RecordTimelineGroup.isLong`): a client of years has hundreds of lines, with
    /// photos.
    @ViewBuilder
    private func stack<Content: View>(isLong: Bool, @ViewBuilder _ content: () -> Content) -> some View {
        if isLong {
            LazyVStack(alignment: .leading, spacing: 0, content: content)
        } else {
            VStack(alignment: .leading, spacing: 0, content: content)
        }
    }

    /// The month, or "To see" and "Before". The first one carries the filter; a client with only a booking has nothing
    /// to filter.
    private func header(_ group: RecordTimelineGroup, isFirst: Bool) -> some View {
        SectionHeader(
            title: title(group.title),
            trailing: isFirst && !items.isEmpty ? .control(AnyView(filterMenu)) : .none, placement: .inline,
            identifier: identifier(group.title)
        )
        .padding(.top, isFirst ? 0 : Spacing.sm)
        .padding(.bottom, Spacing.row)
    }

    private func title(_ title: RecordTimelineGroup.Title) -> Text {
        switch title {
        case .month(let month): Text(verbatim: formatters.monthHeader(month, now: now))
        case .toSee: Text("clientRecord.timeline.toSee")
        case .before: Text("clientRecord.timeline.before")
        case .noDay: Text("clientRecord.timeline.noDay")
        }
    }

    private func identifier(_ title: RecordTimelineGroup.Title) -> String {
        switch title {
        case .month: "clientRecord.timeline.group.month"
        case .toSee: "clientRecord.timeline.group.toSee"
        case .before: "clientRecord.timeline.group.before"
        case .noDay: "clientRecord.timeline.group.noDay"
        }
    }

    private func line(_ item: RecordTimelineItem, isLast: Bool) -> some View {
        RecordTimelineLine(
            item: item, formatters: formatters, now: now, isLast: isLast, actions: actions, loadThumbnail: loadThumbnail
        )
        .id(item.id)
    }

    private var groups: [RecordTimelineGroup] {
        RecordTimelineGroup.make(
            items: shown, next: filter == .all || filter == .visits ? next : nil, newFirst: newFirst,
            calendar: formatters.calendar
        )
    }

    private var shown: [RecordTimelineItem] {
        RecordTimelineBuilder.filtered(items, by: filter, newFirst: newFirst)
    }

    private var rotorLines: [RotorEntry] {
        ClientHistoryRotorEntries.lines(shown, formatters: formatters, now: now)
    }
}
