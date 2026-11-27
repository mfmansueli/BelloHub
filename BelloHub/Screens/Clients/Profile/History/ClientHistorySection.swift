//
//  ClientHistorySection.swift
//  BelloHub
//

import SwiftUI

/// "History", open by default: the last visit on top, then every visit, pending record and booking that did not
/// happen, newest first. Photos with no visit wait in their own card with a way to organize them.
struct ClientHistorySection: View {
    let timeline: ClientTimeline
    let formatters: Formatters
    let now: Date
    let loadThumbnail: (Photo) async -> Data?
    let onOpenVisit: (VisitSummary) -> Void
    let onFillPending: (Appointment) -> Void
    let onOrganizePhotos: () -> Void
    /// Opens a reaction note (WORK-03).
    var onOpenIncident: (Incident) -> Void = { _ in }
    /// The check-ins she kept from the client (FT-10), newest first.
    var checkins: [ClientCheckin] = []

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if timeline.entries.isEmpty, timeline.unlinkedPhotos.isEmpty, checkins.isEmpty {
                EmptyState(
                    icon: .document, title: "clientRecord.history.empty.title",
                    message: "clientRecord.history.empty.message"
                )
                .accessibilityIdentifier("clientRecord.history.empty")
            }
            if let last = timeline.lastVisit {
                Text("clientRecord.history.last")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                VisitTimelineCard(
                    visit: last, formatters: formatters, now: now, isHighlighted: true,
                    loadThumbnail: loadThumbnail, onOpen: { onOpenVisit(last) }
                )
                // The History rotor's first stop (`ClientHistoryRotorEntries`); the lazy rows are found by their ids.
                .id(ClientTimelineEntry.visit(last).id)
            }
            if !timeline.unlinkedPhotos.isEmpty {
                UnlinkedPhotosCard(photos: timeline.unlinkedPhotos, loadThumbnail: loadThumbnail,
                                   onOrganize: onOrganizePhotos)
            }
            if !rest.isEmpty {
                Text("clientRecord.history.timeline")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .padding(.top, Spacing.sm)
                    .accessibilityAddTraits(.isHeader)
                LazyVStack(alignment: .leading, spacing: Spacing.row) {
                    ForEach(rest) { entry in row(entry) }
                }
            }
            if !checkins.isEmpty { ClientCheckinsCard(checkins: checkins, formatters: formatters) }
        }
        // A container, so the identifier names the section and leaves the cards inside it their own: without it the
        // last visit's card was renamed "clientRecord.history" and the UI tests could not find it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.history")
        .lazyRotor(
            "clientRecord.section.history", entries: rotorLines, label: \.label,
            isOffered: !timeline.entries.isEmpty, locale: formatters.locale
        )
    }

    private var rotorLines: [RotorEntry] {
        ClientHistoryRotorEntries.lines(timeline, formatters: formatters, now: now)
    }

    /// Every line but the last visit, which is already on top.
    private var rest: [ClientTimelineEntry] { timeline.linesAfterLastVisit }

    @ViewBuilder
    private func row(_ entry: ClientTimelineEntry) -> some View {
        switch entry {
        case .visit(let visit):
            VisitTimelineCard(visit: visit, formatters: formatters, now: now, loadThumbnail: loadThumbnail,
                              onOpen: { onOpenVisit(visit) })
        case .pendingRecord(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now,
                               onRecord: { onFillPending(appointment) })
        case .notHeld(let appointment):
            TimelineBookingRow(appointment: appointment, formatters: formatters, now: now)
        case .incident(let incident):
            IncidentRow(incident: incident, formatters: formatters, onOpen: { onOpenIncident(incident) })
                .belloCard(cornerRadius: Radius.tile)
        }
    }
}
