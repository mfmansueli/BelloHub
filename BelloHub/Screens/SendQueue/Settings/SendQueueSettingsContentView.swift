//
//  SendQueueSettingsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of "Messages to send" on the mist (MR-G2, D327), the one home of the client reminder (R11): the notice
/// switch, then "What to suggest", one row per kind with its icon, its switch and when it comes in words (its time
/// under it while it is on), the live example of the next reminder, and the rule she cannot change: never at night,
/// never on a day off.
struct SendQueueSettingsContentView: View {
    @State private var viewModel: SendQueueSettingsViewModel
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    init(viewModel: SendQueueSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SettingsSection(title: "sendQueue.settings.section.notice") {
                    ListCard(dividerInset: Spacing.md) {
                        ToggleRow(
                            title: LocalizedStringResource(
                                "sendQueue.settings.notify", defaultValue: "Tell me when there are messages"
                            ).resolved(in: locale),
                            subtitle: LocalizedStringResource(
                                "sendQueue.settings.notify.subtitle",
                                defaultValue: "At most 2 a day, never with a client's name"
                            ).resolved(in: locale),
                            isOn: Binding(get: { viewModel.notifies }, set: { viewModel.setNotifies($0) }),
                            identifier: "sendQueueSettings.notifySwitch"
                        )
                    }
                }
                SettingsSection(title: "sendQueue.settings.whatToSuggest") {
                    ListCard(dividerInset: 72) {
                        ForEach(SendQueueSettingsViewModel.order) { kind in kindRows(kind) }
                    }
                }
                if viewModel.isOn(.reminder) {
                    LiveResultLine(text: Text(verbatim: example), identifier: "sendQueueSettings.example")
                }
                Text(LocalizedStringResource(
                    "sendQueue.settings.footer",
                    defaultValue: "Messages never come up between 9 PM and 8 AM or on days you don’t work."
                ))
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text(LocalizedStringResource("more.row.sendQueue")))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func kindRows(_ kind: SendQueueKind) -> some View {
        ToggleRow(
            title: kind.label.resolved(in: locale), subtitle: timing(kind),
            isOn: Binding(get: { viewModel.isOn(kind) }, set: { viewModel.setOn(kind, $0) }),
            identifier: "sendQueueSettings.switch.\(kind.rawValue)",
            tile: IconTile(icon: SendQueueKindIcon.icon(kind), area: .messages)
        )
        if viewModel.isOn(kind) {
            switch kind.timing {
            case .afterEnd, .afterStart: hoursRow(kind)
            case .reminderHour, .clock: timeRow(kind)
            }
        }
    }

    private func timeRow(_ kind: SendQueueKind) -> some View {
        DatePicker(
            selection: Binding(get: { viewModel.time(kind) }, set: { viewModel.setTime(kind, $0) }),
            displayedComponents: .hourAndMinute
        ) {
            Text(kind == .reminder
                ? LocalizedStringResource("sendQueue.settings.eveningBefore", defaultValue: "The evening before, at")
                : LocalizedStringResource("sendQueue.settings.time", defaultValue: "At"))
                .font(Typography.body).foregroundStyle(Palette.ink)
        }
        .tint(Palette.roseText)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityIdentifier("sendQueueSettings.time.\(kind.rawValue)")
    }

    /// Hours after the visit, in the shared menu row (ROW-1).
    private func hoursRow(_ kind: SendQueueKind) -> some View {
        MenuRow(
            title: "sendQueue.settings.time",
            selection: Binding(get: { viewModel.hours(kind) }, set: { viewModel.setHours(kind, $0) }),
            value: hoursText(kind, viewModel.hours(kind)).resolved(in: locale), titleFont: Typography.body,
            minHeight: Spacing.touchTarget
        ) {
            ForEach(SendQueueSettingsViewModel.hourChoices, id: \.self) { hours in
                Text(hoursText(kind, hours)).tag(hours)
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("sendQueueSettings.hours.\(kind.rawValue)")
    }

    /// "The day before, at 18:00".
    private func timing(_ kind: SendQueueKind) -> String {
        let minutes = NotificationSettingsRules.minutes(of: viewModel.time(kind), calendar: viewModel.calendar)
        return SendQueueTimingText.text(
            for: kind, time: clock(minutes), hours: viewModel.hours(kind), locale: locale
        )
    }

    /// The next reminder as she would meet it, with a sample client tomorrow at 10:00.
    private var example: String {
        let minutes = NotificationSettingsRules.minutes(of: viewModel.time(.reminder), calendar: viewModel.calendar)
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = .medium
        formatter.doesRelativeDateFormatting = true
        let tomorrow = formatter.string(from: Date().addingTimeInterval(86_400))
        return SendQueueTimingText.example(
            reminderTime: clock(minutes), when: "\(tomorrow), \(clock(10 * 60))",
            service: LocalizedStringResource("languageRegion.sample.service").resolved(in: locale), locale: locale
        )
    }

    private func clock(_ minutes: Int) -> String {
        Formatters(locale: locale, timeZone: .current, currencyCode: "EUR")
            .time(minutes: minutes, use24Hour: profile?.profile?.weekConfig.use24Hour)
    }

    private func hoursText(_ kind: SendQueueKind, _ hours: Int) -> LocalizedStringResource {
        kind.timing == .afterEnd
            ? LocalizedStringResource("sendQueue.settings.hoursAfterEnd", defaultValue: "\(hours) hours after it ends")
            : LocalizedStringResource(
                "sendQueue.settings.hoursAfterStart", defaultValue: "\(hours) hours after it starts"
            )
    }
}
