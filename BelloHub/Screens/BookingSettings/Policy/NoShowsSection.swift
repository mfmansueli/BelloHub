//
//  NoShowsSection.swift
//  BelloHub
//

import SwiftUI

/// The no-shows part of Cancellations and no-shows (MR-P2, MR-P3, D285): Protect my calendar, the limit as a menu,
/// what counts (the late-cancel rule reads the free window of the same screen), the counting period, what happens at
/// the limit as a checked list, and the door to the no-show messages. Off, only the switch and its line stay.
struct NoShowsSection: View {
    let viewModel: BookingPolicyViewModel

    @Environment(\.locale) private var locale

    private var noShow: NoShowPolicy { viewModel.noShow }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.section) {
            protection
            if noShow.isOn {
                atLimit
                messagesRow
            }
        }
    }

    private var protection: some View {
        SettingsSection(title: "noShowPolicy.limit.section") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text("noShowPolicy.master.title"), subtitle: text("bookingPolicy.protect.subtitle"),
                    isOn: Binding(get: { noShow.isOn }, set: viewModel.setProtection),
                    identifier: "bookingPolicy.protectSwitch"
                )
                if noShow.isOn {
                    limitRow
                    ToggleRow(
                        title: lateCancelTitle,
                        isOn: Binding(get: { noShow.lateCancelCounts }, set: viewModel.setLateCancelCounts),
                        identifier: "bookingPolicy.lateSwitch", spokenTitle: SpokenLabel.clean(lateCancelTitle)
                    )
                    missedRow
                }
            }
            if noShow.isOn {
                SegmentedChoiceRow(
                    title: "noShowPolicy.period.section",
                    selection: Binding(get: { noShow.countingMonths }, set: viewModel.setCountingMonths),
                    options: NoShowPolicy.countingMonthOptions, label: { monthsLabel($0) },
                    identifier: "bookingPolicy.periodPicker", titleStyle: .header
                )
                Text("noShowPolicy.period.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
            } else {
                StatusLine(text: Text("noShowPolicy.off.note"), icon: .info)
                    .accessibilityIdentifier("bookingPolicy.offNote")
            }
        }
    }

    /// The limit as a native menu (MR-P2: it was a stepper).
    private var limitRow: some View {
        MenuRow(
            title: "noShowPolicy.limit.title",
            selection: Binding(get: { noShow.limit }, set: viewModel.setLimit),
            value: limitLabel(noShow.limit)
        ) {
            ForEach(Array(NoShowPolicy.limitRange), id: \.self) { limit in
                Text(verbatim: limitLabel(limit)).tag(limit)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("bookingPolicy.limitMenu")
    }

    /// A fact, not a setting: a row with no switch and no chip (MR-P2).
    private var missedRow: some View {
        ListRowContent(title: Text("bookingPolicy.counts.noShow")) {
            Text("bookingPolicy.counts.noShow.subtitle")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("bookingPolicy.missedRow")
    }

    private var atLimit: some View {
        SettingsSection(title: "noShowPolicy.action.section") {
            ListCard(dividerInset: Spacing.md) {
                choice(
                    "noShowPolicy.action.tell.title", subtitle: "noShowPolicy.action.tell.subtitle",
                    isSelected: noShow.action == .tell, identifier: "bookingPolicy.action.tell"
                ) { viewModel.setAction(.tell) }
                choice(
                    "noShowPolicy.action.approve.title", subtitle: "noShowPolicy.action.approve.subtitle",
                    isSelected: noShow.action == .approveNewBookings, identifier: "bookingPolicy.action.approve"
                ) { viewModel.setAction(.approveNewBookings) }
                choice(
                    "noShowPolicy.action.pause.title", subtitle: "noShowPolicy.action.pause.subtitle",
                    isSelected: noShow.action == .pauseOnline, identifier: "bookingPolicy.action.pause"
                ) { viewModel.setAction(.pauseOnline) }
            }
        }
    }

    private var messagesRow: some View {
        ListCard(dividerInset: Spacing.md) {
            // A closure link: this screen is pushed by closure from the booking page and from an appointment.
            NavigationLink {
                QuickRepliesView()
            } label: {
                SettingsRow(
                    icon: .chat, area: .messages, title: Text("noShowPolicy.messages.title"),
                    subtitle: Text("noShowPolicy.messages.subtitle"), showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("bookingPolicy.messagesRow")
        }
    }

    // MARK: - Parts

    private func choice(
        _ title: String.LocalizationValue, subtitle: String.LocalizationValue, isSelected: Bool, identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        InlineChoiceRow(
            title: Text(text(title)), subtitle: Text(text(subtitle)), isSelected: isSelected, identifier: identifier,
            action: action
        )
    }

    // MARK: - Words

    private func text(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }

    /// "Canceling less than 24 h before counts": the free window of the same screen, so no going back and forth.
    private var lateCancelTitle: String {
        LocalizedStringResource(
            "bookingPolicy.counts.lateCancel",
            defaultValue: "Canceling less than \(viewModel.cancellation.freeWindowHours)\u{00A0}h before counts"
        ).resolved(in: locale)
    }

    private func limitLabel(_ limit: Int) -> String {
        LocalizedStringResource("clientProfile.chip.noShows", defaultValue: "\(limit) no-shows").resolved(in: locale)
    }

    private func monthsLabel(_ months: Int) -> String {
        LocalizedStringResource("noShowPolicy.period.months", defaultValue: "\(months) months").resolved(in: locale)
    }
}
