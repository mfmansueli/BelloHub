//
//  BookingPolicyView.swift
//  BelloHub
//

import SwiftUI

/// Cancellations and no-shows (MR-P1 to P3, D285): one screen for what used to be Cancellations and changes and
/// No-show protection, which shared the free window and linked to each other. From the top: free changes with the
/// sentence clients read, rescheduling, what clients do after the free window, the reminder and late arrivals, then
/// the no-show protection (limit, what counts, the counting period, what happens at the limit, the messages), and the
/// whole text clients read in one block. Every control saves as she taps (rule 3). Pushed from the booking page; an
/// appointment's "Change my rule" opens it at the no-shows (`Part.noShows`).
struct BookingPolicyView: View {
    /// Where the screen opens.
    enum Part: Hashable {
        case top
        case noShows
    }

    @State private var viewModel: BookingPolicyViewModel
    private let startsAt: Part

    @Environment(\.locale) private var locale

    init(
        editor: BookingSetupEditor, localization: AppLocalization, professionalName: String,
        startsAt: Part = .top, toasts: ToastService? = nil
    ) {
        self.startsAt = startsAt
        _viewModel = State(initialValue: BookingPolicyViewModel(
            editor: editor, localization: localization, professionalName: professionalName, toasts: toasts
        ))
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: "EUR")
    }

    private var cancellation: CancellationPolicy { viewModel.cancellation }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    if let message = viewModel.errorMessage {
                        FailureNotice(message: message, retry: viewModel.dismissError)
                            .accessibilityIdentifier("bookingPolicy.saveError")
                    }
                    freeChanges
                    afterCancel
                    if cancellation.clientCanReschedule { afterMove }
                    reminderAndLate
                    NoShowsSection(viewModel: viewModel).id(Part.noShows)
                    whatClientsRead
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xl)
            }
            .onAppear {
                viewModel.appear()
                if startsAt == .noShows { proxy.scrollTo(Part.noShows, anchor: .top) }
            }
        }
        .screenMist()
        .navigationTitle(Text("bookingPolicy.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Cancellations (MR-P1)

    private var freeChanges: some View {
        ListCard(dividerInset: Spacing.md) {
            MenuRow(
                title: "cancelPolicy.free.title",
                selection: Binding(get: { cancellation.freeWindowHours }, set: viewModel.setFreeWindow),
                value: freeValue(cancellation.freeWindowHours)
            ) {
                ForEach(CancellationPolicy.freeWindowOptions, id: \.self) { hours in
                    Text(verbatim: freeValue(hours)).tag(hours)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("bookingPolicy.windowMenu")
            LiveResultLine(
                // Spoken without the isolates around the quoted line (W8 audit).
                text: Text(spoken: LocalizedStringResource(
                    "bookingSettings.live.quote", defaultValue: "Clients see: “\(viewModel.freeWindowLine)”"
                ), locale: locale),
                identifier: "bookingPolicy.freeLive"
            )
            ToggleRow(
                title: text("cancelPolicy.reschedule.toggle"),
                subtitle: text("cancelPolicy.reschedule.toggleSubtitle"),
                isOn: Binding(get: { cancellation.clientCanReschedule }, set: viewModel.setClientCanReschedule),
                identifier: "bookingPolicy.rescheduleSwitch"
            )
            if cancellation.clientCanReschedule { timesRow }
        }
    }

    /// "How many times per visit": four fixed answers, the native menu under the switch it depends on (D108).
    private var timesRow: some View {
        MenuRow(
            title: "cancelPolicy.reschedule.times",
            selection: Binding(get: { cancellation.maxReschedules }, set: viewModel.setMaxReschedules),
            value: timesLabel(cancellation.maxReschedules)
        ) {
            ForEach(BookingPolicyViewModel.rescheduleOptions, id: \.self) { times in
                Text(verbatim: timesLabel(times)).tag(times)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("bookingPolicy.timesMenu")
    }

    private var afterCancel: some View {
        SettingsSection(title: "bookingPolicy.cancel.header") {
            ListCard(dividerInset: Spacing.md) {
                choice(
                    "bookingPolicy.cancel.self", subtitle: "cancelPolicy.cancel.allow.subtitle",
                    isSelected: cancellation.afterWindowCancel == .allow, identifier: "bookingPolicy.cancel.allow"
                ) { viewModel.setAfterWindowCancel(.allow) }
                choice(
                    "bookingPolicy.cancel.message", subtitle: "cancelPolicy.cancel.message.subtitle",
                    isSelected: cancellation.afterWindowCancel == .message,
                    identifier: "bookingPolicy.cancel.message"
                ) { viewModel.setAfterWindowCancel(.message) }
            }
        }
    }

    private var afterMove: some View {
        SettingsSection(title: "bookingPolicy.move.header") {
            ListCard(dividerInset: Spacing.md) {
                choice(
                    "bookingPolicy.move.request", subtitle: "bookingPolicy.move.request.subtitle",
                    isSelected: cancellation.afterWindowReschedule == .request,
                    identifier: "bookingPolicy.move.request"
                ) { viewModel.setAfterWindowReschedule(.request) }
                choice(
                    "bookingPolicy.cancel.message", subtitle: "cancelPolicy.move.message.subtitle",
                    isSelected: cancellation.afterWindowReschedule == .message,
                    identifier: "bookingPolicy.move.message"
                ) { viewModel.setAfterWindowReschedule(.message) }
            }
        }
    }

    // MARK: - Reminder and late arrivals (MR-P2)

    private var reminderAndLate: some View {
        ListCard(dividerInset: Spacing.md) {
            ToggleRow(
                title: text("cancelPolicy.reminder.toggle"), subtitle: text("bookingPolicy.confirm.subtitle"),
                isOn: Binding(get: { cancellation.askConfirmation }, set: viewModel.setAskConfirmation),
                identifier: "bookingPolicy.confirmSwitch"
            )
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                MenuRow(
                    title: "cancelPolicy.grace.title",
                    selection: Binding(get: { cancellation.graceMinutes }, set: viewModel.setGraceMinutes),
                    value: formatters.minutes(cancellation.graceMinutes)
                ) {
                    ForEach(BookingPolicyViewModel.graceOptions, id: \.self) { minutes in
                        Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                    }
                }
                .accessibilityIdentifier("bookingPolicy.graceMenu")
                Text("bookingPolicy.late.subtitle").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .padding(.bottom, Spacing.sm)
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - What clients read (MR-P3)

    private var whatClientsRead: some View {
        SettingsSection(title: "cancelPolicy.read.title") {
            VStack(alignment: .leading, spacing: Spacing.row) {
                ForEach(Array(viewModel.ruleLines.enumerated()), id: \.offset) { _, line in
                    Text(verbatim: line).font(Typography.body).foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(Spacing.md)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("bookingPolicy.ruleText")
            FooterNote(text: "bookingPolicy.footer", icon: .info)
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

    private func freeValue(_ hours: Int) -> String {
        LocalizedStringResource("bookingPolicy.free.value", defaultValue: "Up to \(hours)\u{00A0}h before")
            .resolved(in: locale)
    }

    private func timesLabel(_ times: Int?) -> String {
        guard let times else { return text("cancelPolicy.times.unlimited") }
        return LocalizedStringResource(
            "bookingPolicy.reschedule.value", defaultValue: "Up to \(times) times per appointment"
        ).resolved(in: locale)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        BookingPolicyView(
            editor: BookingSetupEditor(service: BookingSetupService(vault: VaultService(repository: nil))),
            localization: .en, professionalName: "Maria"
        )
    }
    .environment(ToastService())
}
#endif
