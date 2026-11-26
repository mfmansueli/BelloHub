//
//  BlockTimeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Block time sheet (6.6): which days, the whole day or some hours, a private reason, and
/// what to do with the visits already booked in the closed time. Saving closes the time (`TimeBlockService`) and,
/// when she chose to, cancels those visits **as the professional**, which never counts against a client (D13). Keeping
/// the visits is the default (WORK-14): cancelling several clients is a choice she makes, never a hurried tap. The done
/// screen then tells each cancelled client from one list, one tap per chat, without a sheet each.
@MainActor
@Observable
final class BlockTimeViewModel {
    private(set) var phase = Phase.editing
    private(set) var candidateDays: [Date] = []
    private(set) var selectedDays: Set<Date>
    var scope = ScopeChoice.wholeDay
    private(set) var startMinutes = 9 * 60
    private(set) var endMinutes = 13 * 60
    var reason: BlockReason?
    var visitChoice = BlockPlanner.VisitChoice.keep
    private(set) var appointments: [Appointment] = []
    private(set) var clients: [UUID: Client] = [:]
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?
    private(set) var saveErrorMessage: String?
    private(set) var isSaving = false
    /// The cancelled visits whose chat she opened from the done screen.
    private(set) var opened: Set<UUID> = []
    /// Neither WhatsApp nor Messages could open: the text waits in the share card.
    private(set) var share: SharePayload?

    static let candidateDayCount = 14
    /// The longest stretch "Several days in a row" closes in one go (a long holiday, a leave).
    static let maxRangeDays = 180

    /// The block she opened to change (WORK-13); nil for a new one. Saving replaces it, never doubles it.
    let editing: TimeBlock?
    /// "Several days in a row": every day from `rangeStart` through `rangeEnd`, instead of the chips (WORK-13).
    var usesRange = false {
        didSet { if oldValue != usesRange { reloadForRange() } }
    }
    private(set) var rangeStart: Date
    private(set) var rangeEnd: Date
    private var rangeLoad: Task<Void, Never>?

    let days: CalendarDays
    private let timeBlocks: TimeBlockService
    private let appointmentService: AppointmentService
    private let bookingSetup: BookingSetupService
    private let vault: VaultService
    private let messages: MessageService?
    private let toasts: ToastService
    private let business: AgendaBusinessContext?
    private let timeZoneID: String
    private let now: @Sendable () -> Date

    init(
        day: Date?, timeZoneID: String, firstWeekday: Int = 2,
        appointments: AppointmentService, timeBlocks: TimeBlockService, bookingSetup: BookingSetupService,
        vault: VaultService, messages: MessageService? = nil, business: AgendaBusinessContext? = nil,
        editing: TimeBlock? = nil, toasts: ToastService = ToastService(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.editing = editing
        self.toasts = toasts
        let days = CalendarDays(timeZone: TimeZone(identifier: timeZoneID) ?? .current, firstWeekday: firstWeekday)
        self.days = days
        self.timeZoneID = timeZoneID
        appointmentService = appointments
        self.timeBlocks = timeBlocks
        self.bookingSetup = bookingSetup
        self.vault = vault
        self.messages = messages
        self.business = business
        self.now = now
        let first = days.start(of: editing?.startsAt ?? day ?? now())
        candidateDays = (0..<Self.candidateDayCount).map { days.adding(days: $0, to: first) }
        selectedDays = [first]
        rangeStart = first
        rangeEnd = days.adding(days: 6, to: first)
        if let editing { adopt(editing, day: first) }
    }

    /// A block opened to change starts as it was: its day, the whole day or its hours, and its reason text.
    private func adopt(_ block: TimeBlock, day: Date) {
        let startMinutes = minutes(of: block.startsAt, on: day)
        let endMinutes = minutes(of: block.endsAt, on: day)
        if startMinutes == 0, endMinutes >= 24 * 60 {
            scope = .wholeDay
        } else {
            scope = .someHours
            self.startMinutes = startMinutes
            self.endMinutes = min(endMinutes, 24 * 60)
        }
    }

    private func minutes(of date: Date, on day: Date) -> Int {
        Int(date.timeIntervalSince(day) / 60)
    }

    /// The days the block covers: the chips she chose, or every day of the range.
    var chosenDays: [Date] {
        guard usesRange else { return selectedDays.sorted() }
        var result: [Date] = []
        var day = rangeStart
        while day <= rangeEnd, result.count < Self.maxRangeDays {
            result.append(day)
            day = days.adding(days: 1, to: day)
        }
        return result
    }

    /// Sets the range; the end is never before the start nor more than `maxRangeDays` after it.
    func setRange(start: Date, end: Date) {
        let first = days.start(of: start)
        var last = max(days.start(of: end), first)
        let cap = days.adding(days: Self.maxRangeDays - 1, to: first)
        if last > cap { last = cap }
        guard first != rangeStart || last != rangeEnd else { return }
        rangeStart = first
        rangeEnd = last
        reloadForRange()
    }

    /// The visits of a range beyond the fourteen chips are read again, so the visits it touches are listed.
    private func reloadForRange() {
        guard usesRange else { return }
        rangeLoad?.cancel()
        let interval = DateInterval(start: rangeStart, end: days.interval(of: rangeEnd).end)
        rangeLoad = Task { [weak self, service = appointmentService] in
            guard let visits = try? await service.appointments(in: interval), !Task.isCancelled else { return }
            self?.merge(visits)
        }
    }

    private func merge(_ visits: [Appointment]) {
        let known = Set(appointments.map(\.id))
        appointments += visits.filter { !known.contains($0.id) }
    }

    // MARK: - Reading

    /// Her hours, read in the zone this screen cuts its days in: a day chosen here gets that day's hours even when
    /// they were saved in another zone (`AvailabilitySettings.inTimeZone`).
    var availability: AvailabilitySettings { bookingSetup.availability.inTimeZone(days.calendar.timeZone) }

    var plannedScope: BlockPlanner.Scope {
        scope == .wholeDay ? .wholeDay : .hours(startMinutes: startMinutes, endMinutes: endMinutes)
    }

    var issue: BlockPlanner.Issue? {
        BlockPlanner.issue(days: chosenDays, scope: plannedScope)
    }

    /// The visits each day has inside the time that would be closed.
    var bookedCounts: [Date: Int] {
        BlockPlanner.bookedCounts(
            days: candidateDays, scope: plannedScope, appointments: appointments, settings: availability
        )
    }

    /// The visits the chosen days and hours touch.
    var affectedVisits: [Appointment] {
        BlockPlanner.affected(by: plannedBlocks(), appointments: appointments)
    }

    var cancelsVisits: Bool { visitChoice == .cancelAndInvite && !affectedVisits.isEmpty }

    var canSave: Bool { issue == nil && !isSaving && hasLoaded && errorMessage == nil }

    func clientName(for appointment: Appointment) -> String {
        clients[appointment.clientID]?.name ?? ""
    }

    // MARK: - Choosing

    func toggleDay(_ day: Date) {
        if selectedDays.contains(day) {
            if selectedDays.count > 1 { selectedDays.remove(day) }
        } else {
            selectedDays.insert(day)
        }
    }

    func setStart(minutes: Int) {
        startMinutes = minutes
        if endMinutes <= minutes { endMinutes = min(minutes + 60, 24 * 60) }
    }

    func setEnd(minutes: Int) {
        endMinutes = minutes
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }
        guard let first = candidateDays.first, let last = candidateDays.last else { return }
        do {
            try await bookingSetup.load(timeZoneID: timeZoneID)
            appointments = try await appointmentService.appointments(
                in: DateInterval(start: first, end: days.interval(of: last).end)
            )
            if let repository = vault.repository {
                clients = Dictionary(
                    uniqueKeysWithValues: try await repository.allClients().map { ($0.id, $0) }
                )
            }
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "blockTime.error.load",
                defaultValue: "We could not read your calendar. Check that your iPhone is unlocked and try again."
            ))
        }
    }

    // MARK: - Saving

    /// Closes the time. `reasonText` is the words of the chosen reason in her language.
    @discardableResult
    func saveAsync(reasonText: String?) async -> Bool {
        guard canSave else { return false }
        isSaving = true
        saveErrorMessage = nil
        defer { isSaving = false }
        let blocks = BlockPlanner.blocks(
            days: chosenDays, scope: plannedScope, reason: reasonText, settings: availability
        )
        let affected = BlockPlanner.affected(by: blocks, appointments: appointments)
        do {
            try await timeBlocks.block(blocks)
        } catch {
            saveErrorMessage = Self.nothingChangedMessage
            return false
        }
        // The changed block replaces the one she opened: written first, so a failure never loses her time off.
        guard await replaceEdited(with: blocks) else { return false }
        var outcome = Outcome(blockedDays: blocks.count, cancelled: [], failedCancellations: 0, kept: affected)
        if visitChoice == .cancelAndInvite {
            outcome.kept = []
            let policy = bookingSetup.setup.cancellation
            for visit in affected {
                do {
                    let cancelled = try await appointmentService.cancel(
                        id: visit.id, by: .professional, policy: policy, now: now()
                    )
                    outcome.cancelled.append(cancelled)
                } catch {
                    outcome.failedCancellations += 1
                    outcome.kept.append(visit)
                }
            }
        }
        phase = .done(outcome)
        return true
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    private static var nothingChangedMessage: String {
        String(interface: LocalizedStringResource(
            "blockTime.error.save", defaultValue: "We could not block this time. Nothing was changed. Try again."
        ))
    }

    /// W03: the old block could not be removed after the new one was written. The new one is taken back so "Nothing
    /// was changed" stays true; if that fails too, she is told both blocks are there (it used to say nothing changed).
    private func replaceEdited(with blocks: [TimeBlock]) async -> Bool {
        guard let editing else { return true }
        do {
            try await timeBlocks.removeBlock(id: editing.id)
            return true
        } catch {
            do {
                for block in blocks { try await timeBlocks.removeBlock(id: block.id) }
                saveErrorMessage = Self.nothingChangedMessage
            } catch {
                saveErrorMessage = String(interface: LocalizedStringResource(
                    "blockTime.error.oldKept",
                    defaultValue: "The new time is blocked, but the old block is still there. Remove it in Blocked time."
                ))
            }
            return false
        }
    }

    /// "Remove block" in edit mode: the time can be booked again.
    @discardableResult
    func removeEditedBlock() async -> Bool {
        guard let editing, !isSaving else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            try await timeBlocks.removeBlock(id: editing.id)
            phase = .removed
            return true
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource("calendar.block.remove.failed"))
            return false
        }
    }

    // MARK: - Telling the clients

    /// The chat can open: the screen was given her messages and business.
    var canTell: Bool { messages != nil && business != nil }

    func tell(_ visit: Appointment) {
        Task { await tellAsync(visit) }
    }

    /// Opens the chat of one cancelled client with the cancellation message ready (the same text as 3.5 Cancel); she
    /// reads it and presses send.
    func tellAsync(_ visit: Appointment) async {
        guard let messages, let business, let client = clients[visit.clientID] else {
            // W05: the client is gone (deleted, merged): say it instead of doing nothing.
            toasts.show(AgendaToast.chatFailed, kind: .problem)
            return
        }
        let link = bookingSetup.setup.slug.map { BookingLink(slug: $0).messageText }
        let text = AppointmentMessageComposer.text(
            for: .cancelled,
            values: AppointmentMessageComposer.values(client: client, appointment: visit, link: link),
            localization: business.localization, formatters: business.messageFormatters
        )
        let outcome = await messages.send(
            text: text, to: client.id, phoneE164: client.phoneE164,
            template: AppointmentMessageKind.cancelled.logTemplate, preferred: business.preferredChannel, now: now()
        )
        // W05: "Opened" only when a chat app opened; the share card is not a chat yet (it was a false success).
        switch outcome {
        case .opened:
            opened.insert(visit.id)
            share = nil
            toasts.announce(AgendaToast.chatOpened, haptic: true)
        case .needsShareSheet(let shared):
            share = SharePayload(text: shared)
        }
    }

    // MARK: - Private

    private func plannedBlocks() -> [TimeBlock] {
        BlockPlanner.blocks(days: chosenDays, scope: plannedScope, reason: nil, settings: availability)
    }
}
