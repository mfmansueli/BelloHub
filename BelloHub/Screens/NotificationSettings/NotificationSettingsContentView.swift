//
//  NotificationSettingsContentView.swift
//  BelloHub
//

import SwiftUI

/// What reaches her, on the mist (MR-F1, D326): the New bookings and Cancellations switches the server's pushes follow
/// (SET-02), a line for what always comes, then the switches of what this iPhone raises itself (check-ins, follow-ups,
/// birthdays, the daily summary, records), each with its type's icon, and Hold overnight. Every switch saves on change
/// (R3). The reminders she sends her clients and the names in her calendar live elsewhere (R11): here they are link
/// rows with their value. The system permission is explained honestly at the top: ask once, then Settings.
struct NotificationSettingsContentView: View {
    @State private var viewModel: NotificationSettingsViewModel
    @Environment(\.locale) private var locale
    /// For the names link row; optional so previews without it still build.
    @Environment(NotificationSettingsService.self) private var service: NotificationSettingsService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    init(service: NotificationSettingsService, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: NotificationSettingsViewModel(service: service, toasts: toasts))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                permissionNotice
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message).accessibilityIdentifier("notificationSettings.error")
                }
                forYou
                quietHours
                forClients
                Text("notificationSettings.lockScreen.footer")
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("notificationSettings.lockScreenFooter")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("notificationSettings.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.refresh() }
    }

    // MARK: - Sections

    @ViewBuilder
    private var permissionNotice: some View {
        switch viewModel.permission {
        // Something to do that does not block (D125): one action line each, the old button's words at its end.
        case .ask:
            ActionLine(
                text: Text("notificationSettings.permission.ask.title"),
                actionTitle: Text("notificationSettings.permission.allow"),
                identifier: "notificationSettings.allowButton",
                hint: Text("notificationSettings.permission.ask.message"),
                action: viewModel.askPermission
            )
            .disabled(viewModel.isAsking)
        case .denied:
            ActionLine(
                text: Text("notificationSettings.permission.denied.title"), tone: .attention,
                actionTitle: Text("notificationSettings.permission.openSettings"),
                identifier: "notificationSettings.openSettingsButton",
                hint: Text("notificationSettings.permission.denied.message"),
                action: viewModel.openSettings
            )
        case .granted:
            EmptyView()
        }
    }

    private var forYou: some View {
        SettingsSection(title: "notificationSettings.section.forYou") {
            ListCard(dividerInset: 72) {
                toggle("notificationSettings.newBookings", "notificationSettings.newBookings.subtitle",
                       \.newBookings, "notificationSettings.newBookingsSwitch", tile: tile(.calendar, .agenda))
                toggle("notificationSettings.cancellations", nil,
                       \.cancellations, "notificationSettings.cancellationsSwitch", tile: tile(.close, .agenda))
                Text("notificationSettings.fromPage")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .accessibilityIdentifier("notificationSettings.fromPageNote")
                toggle("notificationSettings.checkIns", "notificationSettings.checkIns.subtitle",
                       \.clientCheckIns, "notificationSettings.checkInsSwitch", tile: tile(.clients, .clients))
                toggle("notificationSettings.followUps", "notificationSettings.followUps.when",
                       \.followUpsDue, "notificationSettings.followUpsSwitch", tile: tile(.refresh, .clients))
                toggle("notificationSettings.birthdays", "notificationSettings.birthdays.subtitle",
                       \.birthdays, "notificationSettings.birthdaysSwitch", tile: tile(.gift, .clients))
                toggle("notificationSettings.dailySummary", dailySummaryAt,
                       \.dailySummary, "notificationSettings.dailySummarySwitch", tile: tile(.list, .rest))
                toggle("notificationSettings.recordsToWrite", "notificationSettings.recordsToWrite.subtitle",
                       \.recordsToWrite, "notificationSettings.recordsToWriteSwitch",
                       tile: tile(.register, .clients))
            }
        }
    }

    private var quietHours: some View {
        SettingsSection(title: "notificationSettings.section.quietHours") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: String(interface: LocalizedStringResource("notificationSettings.holdOvernight")),
                    subtitle: String(interface: LocalizedStringResource("notificationSettings.quietHours.subtitle")),
                    isOn: Binding(get: { viewModel.quietHoursOn }, set: { viewModel.setQuietHours(on: $0) }),
                    identifier: "notificationSettings.quietHoursSwitch", tile: IconTile(icon: .moon, area: .rest)
                )
                if viewModel.quietHoursOn {
                    timeRow("notificationSettings.quietHours.from", date: viewModel.quietFrom,
                            identifier: "notificationSettings.quietFromPicker", onChange: viewModel.setQuietFrom)
                    timeRow("notificationSettings.quietHours.until", date: viewModel.quietUntil,
                            identifier: "notificationSettings.quietUntilPicker", onChange: viewModel.setQuietUntil)
                    Text("notificationSettings.quietHours.urgent")
                        .font(Typography.footnote).foregroundStyle(Palette.ink2)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                }
            }
        }
    }

    /// Where the client reminders and the names in her calendar are set (R11): link rows with their value.
    private var forClients: some View {
        SettingsSection(title: "notificationSettings.section.forClients") {
            ListCard(dividerInset: 72) {
                NavigationLink(value: MoreRoute.sendQueueSettings) {
                    LinkedSettingRow(
                        icon: .send, area: .messages, title: Text("notificationSettings.link.reminders"),
                        value: Text(verbatim: remindersValue)
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("notificationSettings.remindersLink")
                NavigationLink(value: MoreRoute.iPhoneCalendar) {
                    LinkedSettingRow(
                        icon: .calendar, area: .agenda, title: Text("notificationSettings.link.names"),
                        value: Text(spoken: service?.hideNamesOnLockScreen ?? true
                                    ? LocalizedStringResource("notificationSettings.link.namesHidden")
                                    : LocalizedStringResource("notificationSettings.link.namesShown"), locale: locale)
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("notificationSettings.namesLink")
            }
        }
    }

    /// "On, the day before at 18:00 · in Messages to send" or "Off · in Messages to send".
    private var remindersValue: String {
        guard viewModel.prefs.clientRemindersEnabled else {
            return LocalizedStringResource("notificationSettings.link.remindersOff").resolved(in: locale)
        }
        let time = clock(viewModel.prefs.reminderTimeMinutes)
        return LocalizedStringResource(
            "notificationSettings.link.remindersOn", defaultValue: "On, the day before at \(time) · in Messages to send"
        ).resolved(in: locale)
    }

    /// "At 08:00": when the daily summary comes (`NotificationPlanner.dailySummaryMinutes`).
    private var dailySummaryAt: LocalizedStringResource {
        let time = clock(NotificationPlanner.dailySummaryMinutes)
        return LocalizedStringResource("notificationSettings.dailySummary.at", defaultValue: "At \(time)")
    }

    private func tile(_ icon: Icon, _ area: IconTile.Area) -> IconTile {
        IconTile(icon: icon, area: area)
    }

    private func clock(_ minutes: Int) -> String {
        Formatters(locale: locale, timeZone: .current, currencyCode: "EUR")
            .time(minutes: minutes, use24Hour: profile?.profile?.weekConfig.use24Hour)
    }

    // MARK: - Parts

    private func toggle(
        _ title: LocalizedStringResource, _ subtitle: LocalizedStringResource?,
        _ keyPath: WritableKeyPath<NotificationPrefs, Bool>, _ identifier: String, tile: IconTile
    ) -> some View {
        ToggleRow(
            title: title.resolved(in: locale), subtitle: subtitle?.resolved(in: locale),
            isOn: Binding(
                get: { viewModel.prefs[keyPath: keyPath] },
                set: { value in viewModel.update { $0[keyPath: keyPath] = value } }
            ),
            identifier: identifier,
            // A time in the line ("at ⁨08:00⁩") keeps its isolates on screen, not in what VoiceOver reads (W8 audit).
            spokenSubtitle: subtitle.map { SpokenLabel.join([$0.resolved(in: locale)], locale: locale) }, tile: tile
        )
    }

    private func timeRow(
        _ title: LocalizedStringKey, date: Date, identifier: String, onChange: @escaping @MainActor (Date) -> Void
    ) -> some View {
        DatePicker(selection: Binding(get: { date }, set: { onChange($0) }), displayedComponents: .hourAndMinute) {
            Text(title).font(Typography.body).foregroundStyle(Palette.ink)
        }
        .tint(Palette.roseText)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityIdentifier(identifier)
    }
}
