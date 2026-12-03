//
//  VisitTimelineRow.swift
//  BelloHub
//

import SwiftUI

/// One visit on the client's History (14B): the day, the service, what she noted, its photos and, when it matters, the
/// record's state. The edit history is not here: it lives at the end of the visit's details, so the line tells what
/// happened to the client and not to the record. Tapping opens the details.
struct VisitTimelineRow: View {
    let icon: Icon
    let area: IconTile.Area
    let visit: VisitSummary
    let formatters: Formatters
    let now: Date
    let loadThumbnail: (Photo) async -> Data?
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    private static let photoSide: CGFloat = 44

    var body: some View {
        RecordTimelineRow(
            icon: icon, area: area, heading: dayAndKind,
            identifier: "clientRecord.visit.\(visit.id.uuidString)", hint: "clientRecord.visit.openHint",
            label: accessibilityText, onOpen: onOpen, details: { details }, badges: {
                if visit.state == .draft { VisitStateChip(state: visit.state) }
            }
        )
    }

    @ViewBuilder
    private var details: some View {
        Text(verbatim: visit.record.serviceName)
        if let addOns { Text(verbatim: addOns) }
        if let summary = visit.summary {
            Text(verbatim: summary)
        } else if visit.state == .draft {
            Text("clientRecord.visit.draftEmpty")
        }
        if !visit.photos.isEmpty {
            VisitPhotoStrip(photos: visit.photos, size: Self.photoSide, load: loadThumbnail)
                .padding(.vertical, Spacing.xs)
        }
        if !visit.incidents.isEmpty {
            Label {
                Text(LocalizedStringResource(
                    "clientRecord.visit.incidents", defaultValue: "\(visit.incidents.count) reactions logged"
                ).localized(in: locale))
            } icon: {
                Image(icon: .alert)
            }
            .font(Typography.footnoteStrong)
            .foregroundStyle(Palette.coralText)
        }
    }

    private var addOns: String? {
        VisitAddOns.text(visit.record.addOns, formatters: formatters, locale: locale)
    }

    /// "Nov 12 · Visit": when, and the word for what the line is (14B).
    private var dayAndKind: String {
        let day = VisitDateLabel.text(visit.visitDate, formatters: formatters, now: now, locale: locale)
        return LocalizedStringResource("clientRecord.history.visitLine", defaultValue: "\(day) · Visit")
            .resolved(in: locale)
    }

    /// One sentence for VoiceOver: day, service, state, summary and how many photos.
    private var accessibilityText: Text {
        var parts = [dayAndKind, visit.record.serviceName] + (addOns.map { [$0] } ?? [])
        if visit.state == .draft { parts.append(RecordStatus.draft.title.resolved(in: locale)) }
        if let summary = visit.summary { parts.append(summary) }
        if !visit.photos.isEmpty {
            parts.append(LocalizedStringResource(
                "clientRecord.visit.photoCount", defaultValue: "\(visit.photos.count) photos"
            ).resolved(in: locale))
        }
        return Text(verbatim: parts.joined(separator: ", "))
    }
}
