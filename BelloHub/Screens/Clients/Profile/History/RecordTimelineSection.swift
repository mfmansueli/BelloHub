//
//  RecordTimelineSection.swift
//  BelloHub
//

import SwiftUI

/// "History" as one timeline (D128): what changed in her records on top, photos still without a visit, then the
/// chips (All, Visits, Answers, Check-ins) and every line, newest first, or the new ones first when she came from the
/// "Para ver" line. The chips wrap to a second row rather than scroll out of sight (D124).
struct RecordTimelineSection: View {
    let items: [RecordTimelineItem]
    let changes: [RecordChange]
    let unlinkedPhotos: [Photo]
    @Binding var filter: RecordTimelineFilter
    let newFirst: Bool
    let formatters: Formatters
    let now: Date
    let actions: RecordTimelineActions
    let loadThumbnail: (Photo) async -> Data?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if items.isEmpty && unlinkedPhotos.isEmpty {
                EmptyState(
                    icon: .document, title: "clientRecord.history.empty.title",
                    message: "clientRecord.history.empty.message"
                )
                .accessibilityIdentifier("clientRecord.history.empty")
            } else {
                if !changes.isEmpty { RecordChangesCard(changes: changes, formatters: formatters) }
                if !unlinkedPhotos.isEmpty {
                    UnlinkedPhotosCard(photos: unlinkedPhotos, loadThumbnail: loadThumbnail,
                                       onOrganize: actions.organizePhotos)
                }
                if !items.isEmpty { chips }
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

    private var chips: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
            ForEach(RecordTimelineFilter.allCases) { option in
                Button { filter = option } label: { Text(option.title) }
                    .buttonStyle(.belloChip(selected: filter == option))
                    .accessibilityAddTraits(filter == option ? .isSelected : [])
                    .accessibilityIdentifier("clientRecord.timeline.filter.\(option.rawValue)")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.timeline.filters")
    }

    @ViewBuilder
    private var lines: some View {
        if shown.isEmpty, !items.isEmpty {
            Text("clientRecord.timeline.noneOfKind")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("clientRecord.timeline.noneOfKind")
        } else {
            if newFirst, shown.contains(where: \.isNew) {
                group("clientRecord.timeline.toSee", id: "toSee", items: shown.filter(\.isNew))
                group("clientRecord.timeline.before", id: "before", items: shown.filter { !$0.isNew })
            } else if !shown.isEmpty {
                card(shown)
            }
        }
    }

    /// "To see" and "Before", when she came from the line that says there is something to see.
    @ViewBuilder
    private func group(_ title: LocalizedStringKey, id: String, items: [RecordTimelineItem]) -> some View {
        if !items.isEmpty {
            SectionHeader(
                title: Text(title), placement: .inline, identifier: "clientRecord.timeline.group.\(id)"
            )
            card(items)
        }
    }

    /// The lines in one card (14B). Lazy, unlike `ListCard`: a client of years has hundreds of them, with photos.
    private func card(_ items: [RecordTimelineItem]) -> some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(items) { item in
                line(item).overlay(alignment: .top) { if item.id != items.first?.id { divider } }
            }
        }
        .belloCard()
    }

    /// From the edge of the words, after the tile; at the accessibility sizes the tile is above them.
    private var divider: some View {
        Rectangle()
            .fill(Palette.hairline)
            .frame(height: 1)
            .padding(.leading, dynamicTypeSize.isAccessibilitySize
                ? Spacing.md : Spacing.md + IconTile.side + Spacing.row)
            .accessibilityHidden(true)
    }

    private func line(_ item: RecordTimelineItem) -> some View {
        RecordTimelineLine(item: item, formatters: formatters, now: now, actions: actions, loadThumbnail: loadThumbnail)
            .id(item.id)
    }

    private var shown: [RecordTimelineItem] {
        RecordTimelineBuilder.filtered(items, by: filter, newFirst: newFirst)
    }

    private var rotorLines: [RotorEntry] {
        ClientHistoryRotorEntries.lines(shown, formatters: formatters, now: now)
    }
}
