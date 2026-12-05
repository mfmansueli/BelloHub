//
//  CalendarViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Calendar tab (2.3): the day she looks at, the day or week mode, and the visits and blocks
/// of that week and the weeks on each side (the pages a swipe reaches next), which the vault pushes after every change.
/// The layout of a day is `CalendarDayLayout`'s, its free stretches `FreeWindows`', its line `DayBrief`'s and the
/// strip's dots `DayOccupancy`'s; this class only chooses which days to build and keeps the listeners running.
@MainActor
@Observable
final class CalendarViewModel {
    enum Mode: String, CaseIterable, Identifiable, Sendable {
        case day
        case week
        var id: String { rawValue }
    }

    var mode = Mode.day
    /// The start of the day she looks at, in the business time zone.
    private(set) var selectedDay: Date
    /// The day the pages are built around (`CalendarPaging.pages`); it moves only when a jump lands beyond them.
    private(set) var pageAnchor: Date
    private(set) var appointments: [Appointment] = []
    private(set) var blocks: [TimeBlock] = []
    private(set) var clients: [UUID: Client] = [:]
    /// Her services: the shortest active one sizes the free stretches, each one's timing shapes them.
    private(set) var services: [Service] = []
    /// What she wrote to remember for a visit at the client's previous one, by appointment id.
    private(set) var reminders: [UUID: String] = [:]
    /// The days whose visits have arrived at least once; a page outside it shows the skeleton.
    private(set) var loadedRange: DateInterval?
    private(set) var errorMessage: String?

    let days: CalendarDays
    private let appointmentService: AppointmentService
    private let timeBlockService: TimeBlockService
    private let bookingSetup: BookingSetupService
    private let vault: VaultService
    private let timeZoneID: String
    private let rangeListeners = TaskBag()
    private let clientListener = TaskBag()
    private let readers = TaskBag()
    /// The days the visit and block listeners are running for.
    private var listeningRange: DateInterval?
    private var clientsListenerRunning = false

    init(
        timeZoneID: String, firstWeekday: Int = 2,
        appointments: AppointmentService, timeBlocks: TimeBlockService, bookingSetup: BookingSetupService,
        vault: VaultService, now: Date = Date()
    ) {
        let days = CalendarDays(timeZone: TimeZone(identifier: timeZoneID) ?? .current, firstWeekday: firstWeekday)
        self.days = days
        self.timeZoneID = timeZoneID
        appointmentService = appointments
        timeBlockService = timeBlocks
        self.bookingSetup = bookingSetup
        self.vault = vault
        selectedDay = days.start(of: now)
        pageAnchor = days.start(of: now)
    }

    // MARK: - Reading

    /// Her hours, read in the zone this screen cuts its days in: a day chosen here gets that day's hours even when
    /// they were saved in another zone (`AvailabilitySettings.inTimeZone`).
    var availability: AvailabilitySettings { bookingSetup.availability.inTimeZone(days.calendar.timeZone) }

    /// True until the visits of the shown page have arrived once; never while the calendar cannot open (the error).
    var isLoading: Bool { errorMessage == nil && !isLoaded(selectedDay) }

    /// Whether the visits of the page showing `day` (that day, or its week in the week mode) have arrived.
    func isLoaded(_ day: Date) -> Bool {
        guard let loadedRange else { return false }
        let page = mode == .day ? days.interval(of: day) : days.weekInterval(containing: day)
        return loadedRange.start <= page.start && loadedRange.end >= page.end
    }

    /// Whether the visits of the whole week containing `day` have arrived (the week strip's dots).
    func isLoaded(weekOf day: Date) -> Bool {
        guard let loadedRange else { return false }
        let week = days.weekInterval(containing: day)
        return loadedRange.start <= week.start && loadedRange.end >= week.end
    }

    /// The seven days of the week she is in.
    var weekDays: [Date] { days.week(containing: selectedDay) }

    /// The pages the pager holds (days, or the first days of weeks).
    var pages: [Date] { CalendarPaging.pages(around: pageAnchor, mode: mode, days: days) }

    /// The page that shows the selected day.
    var selectedPage: Date { CalendarPaging.page(of: selectedDay, mode: mode, days: days) }

    /// The hours the week of `day` shows: her working hours, widened to every visit and block of that week.
    func visibleMinutes(forWeekOf day: Date) -> CalendarDayLayout.VisibleMinutes {
        let week = days.weekInterval(containing: day)
        return CalendarDayLayout.visibleMinutes(
            settings: availability, appointments: appointments.filter { $0.interval.intersection(with: week) != nil },
            blocks: blocks.filter { $0.interval.intersection(with: week) != nil }, days: days
        )
    }

    /// What every day of a week shares when it is laid out: one hour scale for the week of `day`.
    func scale(forWeekOf day: Date) -> CalendarDayLayout.Scale {
        CalendarDayLayout.Scale(settings: availability, visible: visibleMinutes(forWeekOf: day), days: days)
    }

    func layout(for day: Date) -> CalendarDayLayout {
        let interval = days.interval(of: day)
        return CalendarDayLayout.make(
            day: day, appointments: appointments.filter { $0.interval.intersection(with: interval) != nil },
            blocks: blocks.filter { $0.interval.intersection(with: interval) != nil }, scale: scale(forWeekOf: day)
        )
    }

    /// The visits of one day that the calendar shows, in time order.
    func visits(on day: Date) -> [Appointment] {
        let interval = days.interval(of: day)
        return appointments.filter { CalendarDayLayout.isShown($0) && $0.interval.intersection(with: interval) != nil }
            .sorted { $0.startsAt < $1.startsAt }
    }

    /// The visits of the week containing `day`.
    func visits(inWeekOf day: Date) -> [Appointment] {
        days.week(containing: day).flatMap(visits(on:))
    }

    /// The free stretches of `day` (`FreeWindows`), from `now` on.
    func freeWindows(on day: Date, now: Date) -> [FreeWindow] {
        FreeWindows.windows(on: day, freeInput(now: now), days: days)
    }

    /// What the line under the week strip says about `day`.
    func brief(for day: Date, now: Date) -> DayBrief {
        let input = freeInput(now: now)
        return DayBrief.make(day: day, windows: FreeWindows.windows(on: day, input, days: days), input, days: days)
    }

    /// How full each day of the week containing `day` is (the strip's dots).
    func occupancy(weekOf day: Date, now: Date) -> [Date: DayOccupancy.Reading] {
        DayOccupancy.readings(
            weekOf: day,
            WeekSummary.Input(
                now: now, settings: availability, appointments: appointments, blocks: blocks,
                shortestServiceMinutes: FreeWindows.shortestService(services).map(ServiceOptionRules.shortestMinutes)
                    ?? FreeWindows.fallbackMinutes,
                services: services
            ),
            days: days
        )
    }

    /// Whether she works on `day` (her hours have a stretch on it and it is not a day off).
    func works(on day: Date) -> Bool {
        !FreeSlotsCalculator.workingWindows(on: day, settings: availability).isEmpty
    }

    func appointment(id: UUID) -> Appointment? {
        appointments.first { $0.id == id }
    }

    func clientName(of appointment: Appointment) -> String {
        clients[appointment.clientID]?.name ?? ""
    }

    func reminder(for appointment: Appointment) -> String? {
        reminders[appointment.id]
    }

    func isToday(_ day: Date, now: Date) -> Bool {
        days.isSameDay(day, now)
    }

    /// Whether the week containing `day` has no visit.
    func weekIsEmpty(_ day: Date) -> Bool {
        isLoaded(day) && visits(inWeekOf: day).isEmpty
    }

    // MARK: - Navigation

    /// Shows `day`. Returns how the content gets there: a swipe already scrolled the pager (`.page`), anything else
    /// is a jump the view crossfades. A day beyond the built pages moves their anchor.
    @discardableResult
    func select(day: Date) -> CalendarPaging.Change {
        let newDay = days.start(of: day)
        let change = CalendarPaging.change(from: selectedDay, to: newDay, mode: mode, days: days)
        guard newDay != selectedDay else { return change }
        selectedDay = newDay
        if CalendarPaging.needsNewAnchor(for: newDay, anchor: pageAnchor, mode: mode, days: days) {
            pageAnchor = newDay
        }
        startListeningIfNeeded()
        return change
    }

    /// A swipe of the pager came to rest on `page`: that day, or the same weekday in that week.
    func showPage(_ page: Date) {
        switch mode {
        case .day:
            select(day: page)
        case .week:
            let weeks = (days.calendar.dateComponents([.day], from: selectedPage, to: page).day ?? 0) / 7
            if weeks != 0 { shiftWeek(by: weeks) }
        }
    }

    /// Whether the page shown is the one with today (Today has nothing to do then).
    func isShowingToday(now: Date) -> Bool {
        selectedPage == CalendarPaging.page(of: days.start(of: now), mode: mode, days: days)
    }

    /// The time a booking made from a whole day starts at ("Book anyway", Add on the week list): her first working
    /// time that day, or nine o'clock on a day she does not work.
    func bookingStart(on day: Date) -> Date {
        FreeSlotsCalculator.workingWindows(on: day, settings: availability).first?.start
            ?? days.date(on: day, minutes: 9 * 60)
    }

    /// The day `steps` days (day mode) or weeks (week mode) away (VoiceOver's previous and next).
    func step(by steps: Int) {
        select(day: CalendarPaging.step(selectedDay, by: steps, mode: mode, days: days))
    }

    /// The same weekday `weeks` weeks away (the week strip's swipe, VoiceOver's previous and next week).
    func shiftWeek(by weeks: Int) {
        select(day: CalendarPaging.sameWeekday(as: selectedDay, weeksAway: weeks, days: days))
    }

    // MARK: - Listening

    /// Starts watching the vault. Safe to call again (appearing, retrying): it only restarts what is not running.
    func startListening() {
        guard vault.isAvailable else {
            errorMessage = String(interface: LocalizedStringResource(
                "calendar.error.unavailable",
                defaultValue: "Couldn't open your calendar. Unlock your iPhone and try again."
            ))
            return
        }
        errorMessage = nil
        Task {
            _ = try? await bookingSetup.load(timeZoneID: timeZoneID)
        }
        startClientListener()
        startListeningIfNeeded()
    }

    /// Stops watching and forgets what was loaded, so a sign-out or a lock leaves nothing behind.
    func stopListening() {
        rangeListeners.cancelAll()
        clientListener.cancelAll()
        readers.cancelAll()
        listeningRange = nil
        clientsListenerRunning = false
        appointments = []
        blocks = []
        clients = [:]
        services = []
        reminders = [:]
        loadedRange = nil
    }

    // MARK: - Private

    private func freeInput(now: Date) -> FreeWindows.Input {
        FreeWindows.Input(settings: availability, appointments: appointments, blocks: blocks, services: services,
                          now: now)
    }

    /// The week of the selected day and one week on each side: every page a swipe reaches next is ready.
    private var wantedRange: DateInterval {
        let week = days.weekInterval(containing: selectedDay)
        let before = days.weekInterval(containing: days.adding(days: -7, to: week.start))
        let after = days.weekInterval(containing: days.adding(days: 7, to: week.start))
        return DateInterval(start: before.start, end: after.end)
    }

    private func startClientListener() {
        guard !clientsListenerRunning, let repository = vault.repository else { return }
        clientsListenerRunning = true
        clientListener.add([Task { [weak self] in
            for await list in repository.clients() {
                guard let self, !Task.isCancelled else { return }
                clients = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            }
        }])
    }

    private func startListeningIfNeeded() {
        let range = wantedRange
        guard range != listeningRange else { return }
        listeningRange = range
        rangeListeners.cancelAll()
        // The days already read stay on screen until the new range arrives: a swipe into the next week shows its
        // visits at once, because they were part of the range read around the week before.
        let visits = appointmentService.stream(in: range)
        let closed = timeBlockService.stream(in: range)
        rangeListeners.add([
            Task { [weak self] in
                for await list in visits {
                    guard let self, !Task.isCancelled else { return }
                    appointments = list
                    loadedRange = range
                    readVaultExtras(for: list)
                }
            },
            Task { [weak self] in
                for await list in closed {
                    guard let self, !Task.isCancelled else { return }
                    blocks = list
                }
            }
        ])
    }

    /// Her services and the visits' notes to remember, read again with every change of the visits (the newest read
    /// wins).
    private func readVaultExtras(for visits: [Appointment]) {
        guard let repository = vault.repository else { return }
        readers.cancelAll()
        readers.add([Task { [weak self] in
            let services = (try? await repository.services()) ?? []
            let notes = (try? await VisitRemindersReader(repository: repository).notes(for: visits, now: Date())) ?? [:]
            guard let self, !Task.isCancelled else { return }
            self.services = services
            reminders = notes
        }])
    }
}
