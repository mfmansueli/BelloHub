//
//  VisitDetailHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of a visit's details (D163, V1; 10V, 14O): the service in the serif face with the booking's add-ons, who it
/// was and when, and where the record stands, over the two photos when there is a before and an after, else on the
/// mist. An old record with no visit day says so instead of showing a guessed one, and setting it is the next step.
struct VisitDetailHeader: View {
    let record: TreatmentRecord
    let clientName: String
    let visitDate: RecordVisitDate
    let state: VisitRecordState
    /// Days since her last correction; nil when nothing was corrected.
    let correctedDaysAgo: Int?
    let formatters: Formatters
    let now: Date
    let onPhoto: Bool
    @Environment(\.locale) private var locale

    private var ink: Color { onPhoto ? PhotoOverlayPalette.ink : Palette.ink }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(verbatim: record.serviceName)
                .font(Typography.title)
                .accessibilityAddTraits(.isHeader)
            Text(spoken: dayText, locale: locale)
                .font(Typography.body)
                .accessibilityIdentifier("visitDetail.day")
            if let addOns = VisitAddOns.text(record.addOns, formatters: formatters, locale: locale) {
                Text(verbatim: addOns)
                    .font(Typography.meta)
                    .accessibilityIdentifier("visitDetail.addOns")
            }
            chips.padding(.top, Spacing.xs)
        }
        .foregroundStyle(ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Spacing.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(1)
    }

    /// "Marina Costa · Today, 16:00"; for an old record, when it was written.
    private var dayText: String {
        let day = visitDate.isVisitDay
            ? formatters.recentMoment(visitDate.date, now: now)
            : VisitDateLabel.text(visitDate, formatters: formatters, now: now, locale: locale)
        return [clientName, day].filter { !$0.isEmpty }.map(BidiIsolate.wrap).joined(separator: " · ")
    }

    /// Where the record stands, under the title so the title keeps its line.
    private var chips: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
            switch state {
            case .draft:
                StatusChip(label: "record.status.draft", style: StatusPalette.pending)
            case .open:
                finalized
                EditableUntilChip(lockedAt: record.lockedAt, now: now, phoneClock: formatters.onPhoneClock(.current))
            case .locked:
                finalized
                StatusChip(label: "recordHistory.lock.locked", style: StatusPalette.locked)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.state")
    }

    @ViewBuilder
    private var finalized: some View {
        if let correctedDaysAgo {
            let when = formatters.daysAgo(correctedDaysAgo, inSentence: true)
            StatusChip(
                text: Text(
                    spoken: LocalizedStringResource("visitDetail.chip.corrected", defaultValue: "Corrected \(when)"),
                    locale: locale
                ),
                style: StatusPalette.finalized
            )
        } else {
            StatusChip(label: "record.status.finalized", style: StatusPalette.finalized)
        }
    }
}
