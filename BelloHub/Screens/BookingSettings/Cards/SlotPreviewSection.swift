//
//  SlotPreviewSection.swift
//  BelloHub
//

import SwiftUI

/// "What clients see" (routine item 10): the times her booking page would offer on a sample day, recomputed on the
/// phone as she changes any rule above (`SlotPreviewBuilder`, the same `FreeSlotsCalculator` as the page; no server
/// call). The times shown first are chips; the other bookable ones are one line, as behind "Show all times" on her
/// page. One row pushes the list of the services previewed (D108). The chips are not buttons: nothing here books
/// anything, so they are drawn neutral, not in the selection's accent (MR-BB7, FD-33).
struct SlotPreviewSection: View {
    let viewModel: BookingSettingsViewModel

    @Environment(\.locale) private var locale

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: viewModel.timeZone, currencyCode: viewModel.currencyCode)
    }

    var body: some View {
        SettingsSection(title: "bookingSettings.preview.title", subtitle: "bookingSettings.preview.subtitle") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                if let update = viewModel.previewUpdate {
                    // Level 1 (D125): a short line, read by VoiceOver as it appears (BB8, BB9).
                    Text(update.words.localized(in: locale))
                        .font(Typography.metaStrong).foregroundStyle(Palette.sageText)
                        .accessibilityAddTraits(.updatesFrequently)
                        .accessibilityIdentifier("bookingSettings.preview.updated")
                }
                if viewModel.previewableServices.count > 1 { servicePicker }
                if let preview = viewModel.slotPreview {
                    caption(preview)
                    if preview.isEmpty {
                        Text("bookingSettings.preview.noTimes").font(Typography.meta).foregroundStyle(Palette.ink2)
                            .accessibilityIdentifier("bookingSettings.preview.noTimes")
                    } else {
                        times(preview)
                    }
                } else {
                    Text("bookingSettings.preview.noHours").font(Typography.meta).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("bookingSettings.preview.noHours")
                    // BB10: the way to add them, right under the words that ask for them.
                    NavigationLink(value: MoreRoute.availability) { Text("bookingSettings.preview.openAvailability") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("bookingSettings.preview.openAvailability")
                }
                Text("bookingSettings.preview.footnote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
        }
        // VoiceOver hears the Updated line as it appears (D291): a new Text is not read by itself.
        .onChange(of: viewModel.previewUpdate) { _, update in
            guard let update else { return }
            AccessibilityNotification.Announcement(String(localized: update.words.localized(in: locale))).post()
        }
    }

    // MARK: - Parts

    private var previewedID: UUID? {
        viewModel.previewServiceID ?? SlotPreviewBuilder.defaultService(in: viewModel.services)?.id
    }

    /// No "New service" here: the list only picks which of her services the sample day shows.
    private var servicePicker: some View {
        ChoiceLink(
            title: LocalizedStringResource("bookingSettings.preview.service"),
            value: viewModel.previewableServices.first { $0.id == previewedID }?.name,
            identifier: "bookingSettings.preview.servicePicker", padsEdges: false
        ) {
            ChoiceListView(
                title: LocalizedStringResource("bookingSettings.preview.service"),
                options: viewModel.previewableServices.map {
                    ChoiceOption(id: $0.id, title: $0.name, subtitle: formatters.minutes($0.durationMinutes))
                },
                selection: .single(Binding(get: { previewedID }, set: { viewModel.previewServiceID = $0 })),
                idPrefix: "bookingSettings.preview.service"
            )
        }
    }

    /// "Tuesday, October 13 · Haircut, 45 min. Already booked: Fringe trim at 10:00."
    private func caption(_ preview: SlotPreview) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(spoken: "\(formatters.weekdayDayMonth(preview.day)) · \(serviceText(preview))", locale: locale)
                .font(Typography.metaStrong).foregroundStyle(Palette.ink)
            if let visit = preview.sampleVisit {
                let time = formatters.time(visit.start)
                Text(spoken: LocalizedStringResource(
                    "bookingSettings.preview.booked",
                    defaultValue: "Already booked in this sample: \(visit.serviceName) at \(time)"
                ), locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("bookingSettings.preview.caption")
    }

    private func times(_ preview: SlotPreview) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("bookingSettings.preview.shownFirst").font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                ForEach(preview.shownFirst, id: \.self) { start in
                    Text(verbatim: formatters.time(start))
                        .font(Typography.metaStrong).foregroundStyle(Palette.ink)
                        .padding(.horizontal, Spacing.row)
                        .frame(minHeight: 32)
                        .background(Palette.sunken, in: Capsule())
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: formatters.list(preview.shownFirst.map { formatters.time($0) })))
            .accessibilityIdentifier("bookingSettings.preview.shownFirstTimes")
            if !preview.alsoBookable.isEmpty {
                Text(spoken: LocalizedStringResource(
                    "bookingSettings.preview.moreTimes",
                    defaultValue: "Also open, one more tap away: \(alsoText(preview))"
                ), locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("bookingSettings.preview.alsoBookable")
            }
        }
    }

    // MARK: - Words

    private func serviceText(_ preview: SlotPreview) -> String {
        guard let name = preview.serviceName else {
            return LocalizedStringResource(
                "bookingSettings.preview.sampleService",
                defaultValue: "A \(formatters.minutes(preview.durationMinutes)) visit"
            ).resolved(in: locale)
        }
        return "\(name), \(formatters.minutes(preview.durationMinutes))"
    }

    private func alsoText(_ preview: SlotPreview) -> String {
        formatters.list(preview.alsoBookable.map { formatters.time($0) })
    }
}
