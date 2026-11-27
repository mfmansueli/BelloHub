//
//  WeekGlanceContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the "This week" screen. The numbers come from `WeekSummary`; the bars are the system's progress view,
/// so VoiceOver reads "3 of 4" from the row's own label instead of a drawn rectangle. Every number leads somewhere
/// (WORK-21): a day row and "Left today" open that day in Calendar, "Open slots" scrolls to the free times, the
/// waitlist tile (shown when someone is waiting) opens the waitlist, and the arrows show the weeks before and after.
struct WeekGlanceContent: View {
    @State private var viewModel: WeekGlanceViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    @Environment(\.locale) private var locale
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?

    private static let openSlotsAnchor = "weekGlance.openSlots"

    init(viewModel: WeekGlanceViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    /// People waiting for a time to open; the tile shows only when there are some.
    private var waitingCount: Int { inbox?.snapshot.waiting.count ?? 0 }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    weekSwitcher
                    if let message = viewModel.errorMessage {
                        ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.load() }
                            .padding(.top, Spacing.md)
                            .accessibilityIdentifier("weekGlance.error")
                    }
                    if let summary = viewModel.summary {
                        tiles(summary, proxy: proxy)
                        bookingsByDay(summary)
                        openSlots(summary).id(Self.openSlotsAnchor)
                    } else if viewModel.errorMessage == nil {
                        loading
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
        }
        .background(Palette.bg)
        .navigationTitle(Text("weekGlance.title"))
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await viewModel.loadAsync() }
        .task { await viewModel.loadAsync() }
        .agendaSheet(item: $agendaSheet)
        // A visit booked from a free time changes the numbers: read the week again once the sheet closes.
        .onChange(of: agendaSheet == nil) { _, closed in if closed { viewModel.load() } }
    }

    // MARK: - Sections

    /// The dates of the shown week between the arrows to the weeks before and after, and the way back to this week.
    private var weekSwitcher: some View {
        let week = viewModel.weekInterval
        return VStack(spacing: 0) {
            HStack(spacing: Spacing.sm) {
                Button { viewModel.showWeek(offset: viewModel.weekOffset - 1) } label: {
                    Image(icon: .back).flipsForRightToLeftLayoutDirection(true)
                        .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                }
                .accessibilityLabel(Text("weekGlance.previousWeek"))
                .accessibilityShowsLargeContentViewer()
                .accessibilityIdentifier("weekGlance.previousWeek")
                Text(verbatim: formatters.dayRange(from: week.start, to: week.end.addingTimeInterval(-1)))
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("weekGlance.subtitle")
                Button { viewModel.showWeek(offset: viewModel.weekOffset + 1) } label: {
                    Image(icon: .forward).flipsForRightToLeftLayoutDirection(true)
                        .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                }
                .accessibilityLabel(Text("weekGlance.nextWeek"))
                .accessibilityShowsLargeContentViewer()
                .accessibilityIdentifier("weekGlance.nextWeek")
            }
            if !viewModel.isThisWeek {
                // The 44 pt frame inside the label, so the link answers in it and not in its text line only.
                Button { viewModel.showWeek(offset: 0) } label: {
                    Text("weekGlance.backToThisWeek")
                        .frame(minHeight: Spacing.touchTarget)
                        .contentShape(Rectangle())
                }
                .font(Typography.footnoteStrong)
                .accessibilityIdentifier("weekGlance.thisWeekButton")
            }
        }
        .tint(Palette.roseDeepText)
    }

    private var loading: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 96, cornerRadius: Radius.tileSmall)
            Skeleton(height: 96, cornerRadius: Radius.tileSmall)
            Skeleton(height: 220, cornerRadius: Radius.card)
        }
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("weekGlance.loading")
    }

    private func tiles(_ summary: WeekSummary, proxy: ScrollViewProxy) -> some View {
        VStack(spacing: Spacing.row) {
            HStack(spacing: Spacing.row) {
                // "Left today" is about today, so it shows on this week only.
                if viewModel.isThisWeek {
                    Button { navigation?.openCalendar(on: viewModel.today) } label: {
                        InsightTile(icon: .clock, value: formatters.number(summary.leftToday),
                                    label: "weekGlance.tile.leftToday", tone: .sage)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("weekGlance.tile.leftToday")
                }
                Button {
                    withAnimation { proxy.scrollTo(Self.openSlotsAnchor, anchor: .top) }
                } label: {
                    InsightTile(icon: .calendar, value: formatters.number(summary.openSlotCount),
                                label: "weekGlance.tile.openSlots", tone: .peach)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("weekGlance.tile.openSlots")
            }
            .fixedSize(horizontal: false, vertical: true)
            if waitingCount > 0 {
                NavigationLink(value: AgendaRoute.waitlist) {
                    InsightTile(icon: .bell, value: formatters.number(waitingCount),
                                label: "weekGlance.tile.waitlist", tone: .peach)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("weekGlance.tile.waitlist")
            }
            NavigationLink(value: AgendaRoute.winBack) {
                InsightTile(icon: .clients, value: formatters.number(viewModel.notReturnedCount),
                            label: "weekGlance.tile.notReturned", tone: .rose)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("weekGlance.tile.notReturned")
        }
        .padding(.top, Spacing.md)
    }

    private func bookingsByDay(_ summary: WeekSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "weekGlance.section.byDay")
            ListCard(dividerInset: Spacing.md) {
                ForEach(summary.rows) { row in dayRow(row) }
            }
        }
    }

    private func dayRow(_ row: WeekSummary.DayRow) -> some View {
        let label = String(localized: LocalizedStringResource(
            "weekGlance.day.count", defaultValue: "\(row.booked) of \(row.capacity)", locale: locale
        ))
        let name = row.day.formatted(Date.FormatStyle(locale: locale, calendar: formatters.calendar,
                                                      timeZone: formatters.timeZone)
            .weekday(.abbreviated).month(.abbreviated).day())
        return Button { navigation?.openCalendar(on: row.day) } label: {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    Text(verbatim: name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    if row.isToday {
                        Text("weekGlance.today").font(Typography.footnoteStrong).foregroundStyle(Palette.roseDeepText)
                    }
                    Spacer(minLength: Spacing.sm)
                    Text(verbatim: label).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .motionNumber(label)
                    Image(icon: .forward).iconFont(13, weight: .semibold)
                        .foregroundStyle(Palette.ink3).flipsForRightToLeftLayoutDirection(true)
                        .accessibilityHidden(true)
                }
                ProgressView(value: row.fraction).tint(Palette.sage).accessibilityHidden(true)
                    .motionSettle(row.fraction)
            }
            .padding(Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("weekGlance.day.hint"))
        .accessibilityIdentifier("weekGlance.day.\(Int(row.day.timeIntervalSince1970))")
    }

    private func openSlots(_ summary: WeekSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "weekGlance.section.openSlots")
            if summary.suggestions.isEmpty {
                Text("weekGlance.openSlots.none")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("weekGlance.openSlots.none")
            } else {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(summary.suggestions.enumerated()), id: \.element.id) { index, slot in
                        Button { agendaSheet = .newAppointment(clientID: nil, startsAt: slot.start) } label: {
                            HStack(spacing: Spacing.row) {
                                Image(icon: .clock).foregroundStyle(Palette.roseDeepText).accessibilityHidden(true)
                                Text(verbatim: formatters.dateTime(slot.start))
                                    .font(Typography.body).foregroundStyle(Palette.ink)
                                Spacer(minLength: Spacing.sm)
                                Image(icon: .forward).iconFont(13, weight: .semibold)
                                    .foregroundStyle(Palette.ink3).accessibilityHidden(true)
                            }
                            .padding(.horizontal, Spacing.md)
                            .frame(minHeight: 56)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("weekGlance.slot.\(index)")
                    }
                }
            }
            FooterNote(text: "weekGlance.footer", icon: .info).padding(.top, Spacing.row)
        }
    }
}
