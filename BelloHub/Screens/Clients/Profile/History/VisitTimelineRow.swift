//
//  VisitTimelineRow.swift
//  BelloHub
//

import SwiftUI

/// One visit on the client's History (H1): its day, the service, what she noted, its photos and, when it matters, the
/// record's state. A visit with no day of its own stands on the day it was written, with a hollow dot, and says so
/// (H2). The edit history is not here: it lives at the end of the visit's details, so the line tells what happened to
/// the client and not to the record. Tapping opens the details; a draft's line says "Continue" in the accent and opens
/// the visit form on it (CV-HI1).
struct VisitTimelineRow: View {
    let visit: VisitSummary
    let formatters: Formatters
    let now: Date
    var isLast = false
    let loadThumbnail: (Photo) async -> Data?
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    private static let photoSide: CGFloat = 52

    var body: some View {
        RecordTimelineRow(
            date: visit.visitDate.date, dot: visit.visitDate.isVisitDay ? .area(.clients) : .hollow,
            title: visit.record.serviceName, formatters: formatters, now: now, isLast: isLast,
            identifier: "clientRecord.visit.\(visit.id.uuidString)",
            hint: isDraft ? "clientRecord.visit.continueHint" : "clientRecord.visit.openHint",
            label: accessibilityText, onOpen: onOpen, details: { details }, badges: {
                if isDraft {
                    Text("clientRecord.visit.continue")
                        .font(Typography.metaStrong)
                        .foregroundStyle(Palette.roseText)
                        .accessibilityIdentifier("clientRecord.visit.continue.\(visit.id.uuidString)")
                }
            }
        )
    }

    @ViewBuilder
    private var details: some View {
        if !visit.visitDate.isVisitDay { Text("clientRecord.visit.writtenThatDay") }
        if let addOns { Text(spoken: addOns, locale: locale) }
        if let summary = visit.summary {
            Text(spoken: summary, locale: locale)
        } else if visit.state == .draft {
            Text("clientRecord.visit.draftEmpty")
        }
        if !visit.photos.isEmpty {
            VisitPhotoStrip(photos: visit.photos, size: Self.photoSide, load: loadThumbnail)
                .padding(.vertical, Spacing.xs)
        }
        if !visit.incidents.isEmpty {
            Label {
                Text(spoken: LocalizedStringResource(
                    "clientRecord.visit.incidents", defaultValue: "\(visit.incidents.count) reactions logged"
                ), locale: locale)
            } icon: {
                Image(icon: .alert)
            }
            .font(Typography.footnoteStrong)
            .foregroundStyle(Palette.coralText)
        }
    }

    private var isDraft: Bool { visit.state == .draft }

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
        if isDraft { parts.append(RecordStatus.draft.title.resolved(in: locale)) }
        if let summary = visit.summary { parts.append(summary) }
        if !visit.photos.isEmpty {
            parts.append(LocalizedStringResource(
                "clientRecord.visit.photoCount", defaultValue: "\(visit.photos.count) photos"
            ).resolved(in: locale))
        }
        return Text(verbatim: SpokenLabel.join(parts, locale: locale))
    }
}
