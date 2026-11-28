//
//  IncidentRow.swift
//  BelloHub
//

import SwiftUI

/// One reaction note in the record history: when, how serious, what was seen and done, and "To follow up" while she
/// still means to check in. With `onOpen` the row is a button that opens the note (WORK-03); the note itself is
/// read only.
struct IncidentRow: View {
    let incident: Incident
    let formatters: Formatters
    var onOpen: (() -> Void)?

    var body: some View {
        if let onOpen {
            Button(action: onOpen) {
                HStack(spacing: Spacing.row) {
                    summary
                    Image(icon: .forward)
                        .iconFont(13, weight: .semibold)
                        .foregroundStyle(Palette.ink3)
                        .accessibilityHidden(true)
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("incident.row.openHint"))
            .accessibilityIdentifier("recordHistory.incident.\(incident.id.uuidString)")
        } else {
            summary
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("recordHistory.incident.\(incident.id.uuidString)")
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            // The time and the severity share the line only while both fit whole (ROW-1).
            LabelValueLayout(spacing: Spacing.row, lineSpacing: Spacing.xs) {
                Text(verbatim: formatters.dateTime(incident.occurredAt))
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                IncidentSeverityChip(severity: incident.severity)
            }
            if let symptoms = incident.symptoms {
                Text(verbatim: symptoms).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            }
            if let detail {
                Text(spoken: detail, locale: formatters.locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            if incident.needsFollowUp {
                StatusChip(label: "incident.followUp.pending", style: StatusPalette.pending)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var detail: String? {
        let parts = [incident.area, incident.actionTaken].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
