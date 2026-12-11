//
//  YourHoursSection.swift
//  BelloHub
//

import SwiftUI

/// "Your hours" (MR-BB6, BB6b, D286): the four rules that change which times clients see, in the order she thinks
/// (when I work, how often a time starts, how much breathing room, no gaps), right above "What clients see", which
/// follows every change. The suggestion for her profession comes first while her values differ from it. Her hours and
/// the time between clients live in Availability (R11: one setting, one home), so their rows link there with the value.
struct YourHoursSection: View {
    let viewModel: BookingSettingsViewModel

    @Environment(\.locale) private var locale

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: viewModel.timeZone, currencyCode: viewModel.currencyCode)
    }

    private var availability: AvailabilitySettings { viewModel.availability }

    var body: some View {
        SettingsSection(title: "bookingSettings.group.yourHours") {
            if let suggestion = viewModel.professionSuggestion {
                ProfessionSuggestionCard(
                    professionName: viewModel.professionName, defaults: suggestion.defaults,
                    formatters: formatters, onUse: { Task { await viewModel.useSuggestedDefaults() } }
                )
            }
            ListCard(dividerInset: Spacing.md) {
                availabilityRow
                slotStepRow
                if let line = firstTimesLine {
                    LiveResultLine(
                        text: Text(spoken: LocalizedStringResource(
                            "bookingSettings.live.quote", defaultValue: "Clients see: “\(line)”"
                        ), locale: locale),
                        identifier: "bookingSettings.slotStepLive"
                    )
                }
                bufferRow
                compactRow
            }
        }
    }

    // MARK: - Rows

    private var availabilityRow: some View {
        NavigationLink(value: MoreRoute.availability) {
            SettingsRow(
                icon: .clock, area: .agenda, title: Text("bookingSettings.rules.availability"),
                subtitle: Text(spoken: availabilitySummary, locale: locale), showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("bookingSettings.availabilityRow")
    }

    /// The time between clients lives in Availability (R11); here, its value and where it is changed.
    private var bufferRow: some View {
        NavigationLink(value: MoreRoute.availability) {
            LinkedSettingRow(
                icon: .history, area: .agenda, title: Text("availability.section.buffer"),
                value: Text(verbatim: bufferLabel(availability.bufferMinutes)),
                home: Text("bookingSettings.linked.inAvailability")
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("bookingSettings.bufferRow")
    }

    private var slotStepRow: some View {
        MenuPickerRow(
            title: "bookingSettings.rules.slotStep",
            selection: Binding(
                get: { availability.effectiveSlotStep }, set: { value in Task { await viewModel.setSlotStep(value) } }
            ),
            options: AvailabilitySettings.slotStepChoices(including: availability.effectiveSlotStep),
            label: slotStepLabel, identifier: "bookingSettings.slotStepPicker",
            hint: "bookingSettings.rules.slotStepExample"
        )
    }

    private var compactRow: some View {
        ToggleRow(
            title: LocalizedStringResource("bookingSettings.rules.compact").resolved(in: locale),
            subtitle: LocalizedStringResource("bookingSettings.rules.compactHint").resolved(in: locale),
            isOn: Binding(
                get: { availability.keepsDayCompact }, set: { value in Task { await viewModel.setCompactDay(value) } }
            ),
            identifier: "bookingSettings.compactToggle"
        )
    }

    // MARK: - Words

    private var availabilitySummary: String {
        AvailabilityText(formatters: formatters, firstWeekday: viewModel.firstWeekday).weekSummary(of: availability)
    }

    /// "10:45 · 11:00 · 13:00 · 13:45…": the first times of the sample day, as the start times change them (BB8).
    private var firstTimesLine: String? {
        guard let preview = viewModel.slotPreview, !preview.shownFirst.isEmpty else { return nil }
        let first = preview.shownFirst.prefix(4).map { formatters.time($0) }.joined(separator: " · ")
        return preview.shownFirst.count > 4 ? first + "…" : first
    }

    private func bufferLabel(_ minutes: Int) -> String {
        guard minutes > 0 else { return LocalizedStringResource("availability.buffer.none").resolved(in: locale) }
        return formatters.minutes(minutes)
    }

    private func slotStepLabel(_ minutes: Int) -> String {
        guard minutes > 0 else {
            return LocalizedStringResource("bookingSettings.slotStep.matchService").resolved(in: locale)
        }
        return LocalizedStringResource("bookingSettings.slotStep.every", defaultValue: "Every \(minutes) min")
            .resolved(in: locale)
    }
}
