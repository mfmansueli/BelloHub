//
//  VisitDetailHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of a visit's details (10V, 14O): the day it happened (with a way to set it), the service with the booking's
/// add-ons, and where the record stands. An old record with no visit day says so instead of showing a guessed one.
struct VisitDetailHeader: View {
    let record: TreatmentRecord
    let visitDate: RecordVisitDate
    let state: VisitRecordState
    let formatters: Formatters
    let now: Date
    let onSetDay: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(verbatim: dayText)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("visitDetail.day")
            Text(verbatim: record.serviceName)
                .font(Typography.subtitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let addOns = VisitAddOns.text(record.addOns, formatters: formatters, locale: locale) {
                Text(verbatim: addOns)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("visitDetail.addOns")
            }
            chips
            if !visitDate.isVisitDay {
                Button(action: onSetDay) {
                    Label { Text("visitDetail.setDay") } icon: { Image(icon: .calendar) }
                }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("visitDetail.setDayInline")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
    }

    /// "Today, 16:00" or "Nov 12, 16:00" for a known visit day; for an old record, when it was written.
    private var dayText: String {
        guard visitDate.isVisitDay else {
            return VisitDateLabel.text(visitDate, formatters: formatters, now: now, locale: locale)
        }
        return formatters.recentMoment(visitDate.date, now: now)
    }

    /// Where the record stands, under the title so the title keeps its line.
    private var chips: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
            switch state {
            case .draft:
                StatusChip(label: "record.status.draft", style: StatusPalette.pending)
            case .open:
                StatusChip(label: "record.status.finalized", style: StatusPalette.finalized)
                EditableUntilChip(lockedAt: record.lockedAt, now: now, phoneClock: formatters.onPhoneClock(.current))
            case .locked:
                StatusChip(label: "record.status.finalized", style: StatusPalette.finalized)
                StatusChip(label: "recordHistory.lock.locked", style: StatusPalette.locked)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.state")
    }
}
