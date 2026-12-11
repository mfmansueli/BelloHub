//
//  SendQueueContentView.swift
//  BelloHub
//

import SwiftUI

/// The whole send queue (canvas board "Ver tudo"): "Send one by one", then Now, Later today (with each time), the next
/// days, Done today (each with "I didn't send it") and one line for what was left behind today, with "Send anyway". A
/// client with no number says so and offers "Add", which opens her record's edit. Empty, loading and error states are
/// `ScreenStateView`'s. At the end, "When to suggest" opens Messages to send, where each kind's time is set (MR-G3).
struct SendQueueContentView: View {
    @State private var viewModel: SendQueueViewModel
    @State private var oneByOne: SendQueueRun?
    @State private var showsLeftBehind = false
    /// A "Follow-up photos" row: its form's send sheet (P8).
    @State private var formLinkItem: SendQueueItem?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale
    @Environment(NotificationSettingsService.self) private var notifications: NotificationSettingsService?

    init(viewModel: SendQueueViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var formatters: Formatters { viewModel.settings.formatters(locale: locale) }

    var body: some View {
        TimelineView(.everyMinute) { context in
            ScrollView {
                ScreenStateView(
                    phase: viewModel.phase(now: context.date), prefix: "sendQueue", retry: viewModel.start
                ) {
                    EmptyState(
                        icon: .chat,
                        title: Text(LocalizedStringResource("sendQueue.empty.title", defaultValue: "Nothing to send")),
                        message: Text(LocalizedStringResource(
                            "sendQueue.empty.message",
                            defaultValue:
                                "Reminders, aftercare and birthday wishes show up here when it’s time to send them."
                        ))
                    )
                } content: {
                    sections(viewModel.queue(now: context.date), now: context.date)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
            .accessibilityIdentifier("sendQueue.screen")
        }
        .screenMist()
        .navigationTitle(Text(LocalizedStringResource("sendQueue.title")))
        .toolbarTitleDisplayMode(.inlineLarge)
        .refreshable { await viewModel.refreshAsync() }
        .task { viewModel.start() }
        .sendOneByOne(item: $oneByOne)
        .sendQueueFormLink($formLinkItem)
    }

    // MARK: - Sections

    private func sections(_ queue: SendQueue, now: Date) -> some View {
        let wording = SendQueueWording(formatters: formatters, now: now)
        return VStack(alignment: .leading, spacing: Spacing.row) {
            if !queue.oneByOne.isEmpty {
                Button { oneByOne = SendQueueRun(items: queue.oneByOne) } label: {
                    HStack(spacing: Spacing.sm) {
                        Text(LocalizedStringResource("sendQueue.sendOneByOne"))
                        Text(verbatim: formatters.number(queue.oneByOne.count)).monospacedDigit()
                    }
                }
                .buttonStyle(.belloPrimary)
                .padding(.top, Spacing.md)
                .accessibilityIdentifier("sendQueue.sendOneByOne")
            }
            section("sendQueue.section.now", items: queue.now, wording: wording, id: "now") {
                .waiting(viewModel.channel(for: $0))
            }
            section("sendQueue.section.laterToday", items: queue.laterToday, wording: wording, id: "laterToday") { _ in
                .later
            }
            ForEach(viewModel.upcomingDays(queue), id: \.day) { day in
                let title = Text(verbatim: wording.dayTitle(day.day))
                section(title, items: day.items, wording: wording, id: "day") { _ in .later }
            }
            section("sendQueue.section.doneToday", items: queue.doneToday, wording: wording, id: "doneToday") { _ in
                .done
            }
            leftBehind(queue.leftBehind, wording: wording)
            whenToSuggest
        }
    }

    /// The door to the settings of the queue: the kinds, their times and the notice (D176).
    @ViewBuilder
    private var whenToSuggest: some View {
        if let notifications {
            let prefs = notifications.prefs
            let time = formatters.time(minutes: prefs.reminderTimeMinutes)
            ListCard(dividerInset: 72) {
                NavigationLink { SendQueueSettingsView() } label: {
                    LinkedSettingRow(
                        icon: .send, area: .messages, title: Text("sendQueue.door.whenToSuggest"),
                        value: Text(verbatim: SendQueueDoorText.value(prefs, reminderTime: time, locale: locale))
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("sendQueue.whenToSuggest")
            }
            .environment(\.isOnMist, false)
            .padding(.top, Spacing.section)
        }
    }

    @ViewBuilder
    private func section(
        _ title: LocalizedStringResource, items: [SendQueueItem], wording: SendQueueWording, id: String,
        style: @escaping (SendQueueItem) -> SendQueueRow.Style
    ) -> some View {
        section(Text(title), items: items, wording: wording, id: id, style: style)
    }

    @ViewBuilder
    private func section(
        _ title: Text, items: [SendQueueItem], wording: SendQueueWording, id: String,
        style: @escaping (SendQueueItem) -> SendQueueRow.Style
    ) -> some View {
        if !items.isEmpty {
            SectionHeader(title: title, identifier: "sendQueue.section.\(id)")
            ListCard(dividerInset: PersonRowMetrics.dividerInset) {
                ForEach(items) { item in
                    SendQueueRow(item: item, wording: wording, style: style(item)) { act(on: item, style: style(item)) }
                }
            }
            .environment(\.isOnMist, false)
        }
    }

    /// "Left behind today: 2", one quiet line that opens its rows (no guilt list: they are only listed on demand).
    @ViewBuilder
    private func leftBehind(_ items: [SendQueueItem], wording: SendQueueWording) -> some View {
        if !items.isEmpty {
            let count = items.count
            DisclosureGroup(isExpanded: $showsLeftBehind) {
                ListCard(dividerInset: PersonRowMetrics.dividerInset) {
                    ForEach(items) { item in
                        SendQueueRow(item: item, wording: wording, style: .leftBehind) {
                            act(on: item, style: .leftBehind)
                        }
                    }
                }
                .environment(\.isOnMist, false)
                .padding(.top, Spacing.sm)
            } label: {
                Text(LocalizedStringResource(
                    "sendQueue.section.leftBehind", defaultValue: "Left behind today: \(count)"
                ))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .tint(Palette.ink2)
            .padding(.top, Spacing.section)
            .accessibilityIdentifier("sendQueue.leftBehind")
        }
    }

    private func act(on item: SendQueueItem, style: SendQueueRow.Style) {
        if item.kind.opensFormLink, item.hasPhone {
            switch style {
            case .waiting, .leftBehind:
                formLinkItem = item
                return
            case .later, .done: break
            }
        }
        switch style {
        case .waiting:
            if item.hasPhone {
                oneByOne = SendQueueRun(items: [item])
            } else {
                navigation?.openClientEdit(item.client.id)
            }
        case .later: break
        case .done: viewModel.notSent(item)
        case .leftBehind: oneByOne = viewModel.sendAnyway(item)
        }
    }
}
