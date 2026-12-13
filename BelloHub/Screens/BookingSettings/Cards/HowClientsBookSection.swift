//
//  HowClientsBookSection.swift
//  BelloHub
//

import SwiftUI

/// "How clients book" (MR-BB5, D286): whether the page takes bookings (off opens the pause sheet, B5; while paused,
/// the return date and the way back), new clients confirmed first, guests, minimum and maximum notice, and the one door
/// to Cancellations and no-shows. Nothing sits behind "More options": every rule is a row with its example line (owner,
/// 2026-12-10). Every control saves as she taps.
struct HowClientsBookSection: View {
    let viewModel: BookingSettingsViewModel
    let formatters: Formatters
    let onPause: () -> Void

    @Environment(\.locale) private var locale

    private var availability: AvailabilitySettings { viewModel.availability }

    var body: some View {
        SettingsSection(title: "bookingSettings.group.howClientsBook") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text("bookingSettings.accepting.title"),
                    subtitle: acceptingValue,
                    // The pause date keeps its isolates on screen; VoiceOver reads it without them (W8 audit).
                    spokenSubtitle: SpokenLabel.join([acceptingValue], locale: locale),
                    isOn: Binding(
                        get: { viewModel.isAccepting },
                        set: { open in if open { Task { await viewModel.resume() } } else { onPause() } }
                    ),
                    identifier: "bookingSettings.acceptingSwitch"
                )
                if !viewModel.isAccepting { pauseDetails }
                ToggleRow(
                    title: text("bookingSettings.confirmNew.title"),
                    subtitle: text("bookingSettings.confirmNew.subtitle"),
                    isOn: Binding(
                        get: { viewModel.setup.page.confirmNewClients }, set: viewModel.setConfirmNewClients
                    ),
                    identifier: "bookingSettings.confirmNewSwitch"
                )
                guestsRow
                noticeRow
                windowRow
                policyRow
            }
        }
    }

    // MARK: - Pause

    /// "Accepting", or "Paused until Jan 5" / "Paused".
    private var acceptingValue: String {
        guard !viewModel.isAccepting else { return text("bookingSettings.accepting.value") }
        guard let until = viewModel.returnDate else { return text("more.row.bookingPage.paused") }
        let date = formatters.dayMonth(until)
        return LocalizedStringResource("more.row.bookingPage.pausedUntil", defaultValue: "Paused until \(date)")
            .resolved(in: locale)
    }

    /// While paused: the return date (or "not sure yet"), the way to change it and the way to open bookings again.
    private var pauseDetails: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if let returnDate = viewModel.returnDate {
                datePickerRow(returnDate)
                Button { Task { await viewModel.setReturnDate(nil) } } label: { Text("bookingSettings.backOn.clear") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("bookingSettings.clearReturnDateButton")
            } else {
                noReturnDateRow
            }
            Text("bookingSettings.paused.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
            Button { Task { await viewModel.resume() } } label: { Text("bookingSettings.resume") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("bookingSettings.resumeButton")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func datePickerRow(_ returnDate: Date) -> some View {
        DatePicker(
            selection: Binding(get: { returnDate }, set: { date in Task { await viewModel.setReturnDate(date) } }),
            in: viewModel.earliestReturnDate..., displayedComponents: .date
        ) {
            Text("bookingSettings.backOn").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
        }
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
        .accessibilityIdentifier("bookingSettings.returnDatePicker")
    }

    @ViewBuilder
    private var noReturnDateRow: some View {
        LabeledValueRow("bookingSettings.backOn", style: .setting, placement: .inset) {
            Text("bookingSettings.backOn.none")
        }
        .accessibilityIdentifier("bookingSettings.noReturnDate")
        Button {
            let week = formatters.calendar.date(byAdding: .day, value: 7, to: viewModel.earliestReturnDate)
            Task { await viewModel.setReturnDate(week) }
        } label: {
            Text("bookingSettings.pause.chooseDate")
        }
        .buttonStyle(.belloLink)
        .accessibilityIdentifier("bookingSettings.chooseReturnDateButton")
    }

    // MARK: - Rules

    private var guestsRow: some View {
        StepperRow(
            value: Binding(get: { viewModel.setup.page.maxGuests }, set: viewModel.setMaxGuests),
            range: BookingPageSettings.guestRange, identifier: "bookingSettings.guestsStepper",
            spokenValue: Text(guestsValue)
        ) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("bookingSettings.guests.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text("bookingSettings.guests.subtitle").font(Typography.meta).foregroundStyle(Palette.ink2)
                Text(guestsValue).font(Typography.metaStrong).foregroundStyle(Palette.ink)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }

    private var noticeRow: some View {
        MenuPickerRow(
            title: "bookingSettings.rules.notice",
            selection: Binding(
                get: { availability.minNoticeHours },
                set: { value in Task { await viewModel.setMinNoticeHours(value) } }
            ),
            options: viewModel.options(AvailabilityEditor.minNoticeOptions, including: availability.minNoticeHours),
            label: noticeLabel, identifier: "bookingSettings.noticePicker", hint: "bookingSettings.rules.noticeExample"
        )
    }

    private var windowRow: some View {
        MenuPickerRow(
            title: "bookingSettings.rules.window",
            selection: Binding(
                get: { availability.maxDaysAhead }, set: { value in Task { await viewModel.setMaxDaysAhead(value) } }
            ),
            options: viewModel.options(AvailabilityEditor.windowOptions, including: availability.maxDaysAhead),
            label: windowLabel, identifier: "bookingSettings.windowPicker", hint: "bookingSettings.rules.windowExample"
        )
    }

    /// One door for Cancellations and no-shows (MR-P1, D285): the value says the free window and, while protection
    /// is on, the limit.
    private var policyRow: some View {
        NavigationLink {
            BookingPolicyView(
                editor: viewModel.editor, localization: viewModel.localization,
                professionalName: viewModel.professionalName, toasts: viewModel.toasts
            )
        } label: {
            SettingsRow(
                icon: .repeatArrows, area: .agenda, title: Text("bookingPolicy.title"),
                subtitle: Text(spoken: BookingSetupSummary.policy(
                    viewModel.setup.cancellation, noShow: viewModel.setup.noShow, locale: locale
                ), locale: locale),
                showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("bookingSettings.policyRow")
    }

    // MARK: - Words

    private func text(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }

    private var guestsValue: String {
        let guests = viewModel.setup.page.maxGuests
        guard guests > 0 else { return text("bookingSettings.guests.none") }
        return LocalizedStringResource("bookingSettings.guests.value", defaultValue: "Up to \(guests)")
            .resolved(in: locale)
    }

    private func noticeLabel(_ hours: Int) -> String {
        guard hours > 0 else { return LocalizedStringResource("bookingSettings.notice.none").resolved(in: locale) }
        return LocalizedStringResource("bookingSettings.notice.hours", defaultValue: "\(hours) hours")
            .resolved(in: locale)
    }

    private func windowLabel(_ days: Int) -> String {
        LocalizedStringResource("bookingSettings.window.days", defaultValue: "\(days) days ahead")
            .resolved(in: locale)
    }
}
