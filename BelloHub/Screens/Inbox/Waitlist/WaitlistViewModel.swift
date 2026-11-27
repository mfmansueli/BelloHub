//
//  WaitlistViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of 2.9 Waitlist: the time that opened up and the people waiting. An offer needs the server's
/// answer at once (the first to accept gets the time), so it is not queued: offline, it fails and says so. Once the
/// server holds the time, "Send" opens WhatsApp with the offer and its one-time link (D14: she presses send).
@MainActor
@Observable
final class WaitlistViewModel {
    /// Where an offer to one person stands.
    enum OfferResult: Equatable, Sendable {
        /// The server holds the time for this person until `until`; `holdKey` makes their one-time link.
        case offered(until: Date, holdKey: String)
        case slotTaken
    }

    private(set) var offering: Set<String> = []
    /// People whose offer the server refused because the time is gone (this visit of the screen).
    private(set) var takenFor: Set<String> = []
    /// Open times the server said are gone: nobody is offered them again from this screen.
    private(set) var takenTimes: Set<Date> = []
    /// HOME-08: the person she offers a time of her choice (nobody's cancelled time fits their days).
    var choosingTimeFor: WaitlistRequest?
    var chosenStart = Date()
    private(set) var errorMessage: String?
    /// Phones of her clients who cancel often (`CancelsOftenLookup`), for the chip on their rows.
    private(set) var cancelsOftenPhones: Set<String> = []
    /// Offers whose chat she opened in this visit of the screen.
    private(set) var sent: Set<String> = []
    /// Neither WhatsApp nor Messages opened: the text waits in the share sheet card.
    private(set) var shareText: String?

    let timeZone: TimeZone
    /// The time she just freed, when she came from Cancel (WORK-09).
    let freed: WaitlistBoard.OpenTime?
    @ObservationIgnored private let sync: BookingSyncService
    @ObservationIgnored private let vault: VaultService?
    @ObservationIgnored private let messages: MessageService?
    @ObservationIgnored private let link: BookingLink?
    @ObservationIgnored private let business: AgendaBusinessContext?
    /// The app's toast (TS-04); nil in tests that do not read it.
    @ObservationIgnored private let toasts: ToastService?
    @ObservationIgnored private let now: @Sendable () -> Date

    /// How one offer ended, so each caller says the right thing (TS-04: a refusal never closes the sheet as a success).
    private enum Attempt: Equatable {
        case offered
        case taken
        case failed
        /// Nothing was sent: the person cannot be offered now, or an offer to them is already on its way.
        case skipped
    }

    init(
        sync: BookingSyncService, timeZone: TimeZone, vault: VaultService? = nil, messages: MessageService? = nil,
        link: BookingLink? = nil, business: AgendaBusinessContext? = nil, freed: WaitlistBoard.OpenTime? = nil,
        toasts: ToastService? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.toasts = toasts
        self.freed = freed
        self.sync = sync
        self.timeZone = timeZone
        self.vault = vault
        self.messages = messages
        self.link = link
        self.business = business
        self.now = now
    }

    // MARK: - Reading

    func board(now: Date) -> WaitlistBoard {
        WaitlistBoard.make(snapshot: sync.snapshot, timeZone: timeZone, now: now, freed: freed)
    }

    var isLoading: Bool { sync.isLoading && sync.snapshot.syncedAt == nil }

    var syncErrorMessage: String? { sync.errorMessage }

    func cancelsOften(_ entry: WaitlistRequest) -> Bool {
        CancelsOftenLookup.cancelsOften(phone: entry.phone, in: cancelsOftenPhones)
    }

    /// Reads her clients and visits once, for the "Cancels often" chip.
    func loadHabits() async {
        guard let repository = vault?.repository,
              let clients = try? await repository.allClients(),
              let visits = try? await repository.loadAppointments(in: Self.anyTime)
        else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        cancelsOftenPhones = CancelsOftenLookup.phones(
            clients: clients, appointments: visits, now: now(), calendar: calendar
        )
    }

    private static let anyTime = DateInterval(start: .distantPast, end: .distantFuture)

    /// An open time was given to somebody else, or the server said it is gone.
    var isTimeTaken: Bool { !takenTimes.isEmpty }

    /// The open time this person can be offered: the earliest their days cover that the server has not refused.
    func match(for entry: WaitlistRequest, now: Date) -> WaitlistBoard.OpenTime? {
        board(now: now).matches[entry.id].flatMap { takenTimes.contains($0.startsAt) ? nil : $0 }
    }

    /// Nobody's cancelled time fits, but the person named a service: she can offer a time of her choice.
    func canChooseTime(for entry: WaitlistRequest, now: Date) -> Bool {
        board(now: now).matches[entry.id] == nil && entry.serviceId?.isEmpty == false
            && (entry.isWaiting || canOfferAgain(entry, now: now))
    }

    /// HOME-05: an offer held on the server is read from the inbox snapshot, so it survives leaving the screen and
    /// ends when its hold expires.
    func result(for entry: WaitlistRequest, now: Date) -> OfferResult? {
        if takenFor.contains(entry.id) { return .slotTaken }
        guard let held = sync.snapshot.liveOffer(.waitlist, targetID: entry.id, now: now) else { return nil }
        return .offered(until: held.expiresAt, holdKey: held.holdKey)
    }

    /// Offered before, and the hold ran out without a booking: the person can be offered again.
    func canOfferAgain(_ entry: WaitlistRequest, now: Date) -> Bool {
        entry.status == .offered && result(for: entry, now: now) == nil
    }

    // MARK: - Actions

    func offer(_ entry: WaitlistRequest, now: Date = Date()) {
        Task { await offerAsync(entry, now: now) }
    }

    /// One person's Offer: the row shows "Offered until", so VoiceOver hears it; a failure is a toast, because the row
    /// may be far from the top of the list (I11).
    func offerAsync(_ entry: WaitlistRequest, now: Date = Date()) async {
        switch await offerMatch(entry, now: now) {
        case .offered: toasts?.announce(Self.text(.offered), haptic: true)
        case .failed: offerFailed { [weak self] in self?.offer(entry) }
        case .taken, .skipped: break
        }
    }

    /// The open time that fits the person, offered; a time the server says is gone is not offered again.
    private func offerMatch(_ entry: WaitlistRequest, now: Date) async -> Attempt {
        guard let open = match(for: entry, now: now) else { return .skipped }
        let service = WaitlistBoard.service(for: entry, at: open)
        let attempt = await send(
            offerTo: entry, serviceID: service.id, serviceName: service.name, at: open.startsAt, now: now
        )
        if attempt == .taken {
            takenTimes.insert(open.startsAt)
            takenFor.insert(entry.id)
        }
        return attempt
    }

    /// HOME-08: opens the time picker on the next day at the same hour as now, rounded to the hour.
    func beginChoosingTime(for entry: WaitlistRequest) {
        let start = now().addingTimeInterval(86_400)
        chosenStart = Date(timeIntervalSince1970: (start.timeIntervalSince1970 / 3_600).rounded(.up) * 3_600)
        errorMessage = nil
        choosingTimeFor = entry
    }

    func offerChosenTime() {
        Task { await offerChosenTimeAsync() }
    }

    /// Offers the person's own service at the time she chose; the server says whether it fits her rules. The sheet
    /// closes only once the server held the time (I13: a refusal used to close it as if the offer was made); a time
    /// that has passed says so in the sheet instead of doing nothing.
    func offerChosenTimeAsync() async {
        guard let entry = choosingTimeFor, let serviceID = entry.serviceId else { return }
        guard chosenStart > now() else {
            errorMessage = String(interface: LocalizedStringResource(
                "inbox.error.timePassed", defaultValue: "That time has passed. Choose a later one."
            ))
            return
        }
        let attempt = await send(
            offerTo: entry, serviceID: serviceID, serviceName: entry.serviceName ?? "", at: chosenStart, now: now()
        )
        switch attempt {
        case .offered:
            choosingTimeFor = nil
            toasts?.showOnReturn(Self.text(.offered), kind: .sent)
        case .taken:
            errorMessage = String(interface: LocalizedStringResource("waitlist.chooseTime.taken"))
        case .failed, .skipped:
            // A failure keeps its words in the open sheet; a skip (already on its way) leaves the sheet as it is.
            break
        }
    }

    /// One offer to the server.
    private func send(
        offerTo entry: WaitlistRequest, serviceID: String, serviceName: String, at startsAt: Date, now: Date
    ) async -> Attempt {
        guard entry.isWaiting || canOfferAgain(entry, now: now), !offering.contains(entry.id) else { return .skipped }
        offering.insert(entry.id)
        errorMessage = nil
        defer { offering.remove(entry.id) }
        do {
            let offer = WaitlistOffer(waitlistId: entry.id, serviceId: serviceID, startsAt: startsAt)
            guard case .slotTaken = try await sync.offer(offer, serviceName: serviceName) else { return .offered }
            return .taken
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return .failed
        }
    }

    private func offerFailed(retry: @escaping @MainActor () -> Void) {
        toasts?.show(Self.text(.offerFailed), kind: .problem, action: ToastAction(.tryAgain, perform: retry))
    }

    /// Offers each person waiting their open time, one after the other; a time the server refused is not offered again.
    func offerAll(now: Date = Date()) {
        Task { await offerAllAsync(now: now) }
    }

    /// One toast for the whole round (I12): how many got the time, or the failure that stopped it.
    func offerAllAsync(now: Date = Date()) async {
        var offered = 0
        for entry in board(now: now).offerable where match(for: entry, now: now) != nil {
            switch await offerMatch(entry, now: now) {
            case .offered: offered += 1
            case .failed:
                offerFailed { [weak self] in self?.offerAll() }
                return
            case .taken, .skipped: break
            }
        }
        guard offered > 0 else { return }
        toasts?.show(
            String(interface: LocalizedStringResource(
                "toast.waitlist.offeredAll", defaultValue: "Offered to \(offered) people"
            )),
            kind: .sent
        )
    }

    /// Send can work: she has a booking address (an offer needs her page online anyway) and a way to open a chat.
    var canSend: Bool { link != nil && messages != nil && business != nil }

    /// The offer's text for this person, or nil before the server held the time (or without her booking address).
    func offerText(for entry: WaitlistRequest, now: Date) -> String? {
        guard let held = sync.snapshot.liveOffer(.waitlist, targetID: entry.id, now: now), let link, let business
        else { return nil }
        let input = WaitlistOfferMessage.Input(
            personName: entry.name, serviceName: held.serviceName, startsAt: held.startsAt, heldUntil: held.expiresAt,
            link: held.url(link: link)
        )
        return WaitlistOfferMessage.text(
            input, localization: business.localization, formatters: business.messageFormatters
        )
    }

    func send(_ entry: WaitlistRequest) {
        Task { await sendAsync(entry) }
    }

    /// Opens WhatsApp (or Messages, or the share sheet) with the offer ready; she presses send.
    /// I14: "Send again" and the announcement only when a chat opened; when only the share card could show, the
    /// card is the answer and the row still says Send.
    func sendAsync(_ entry: WaitlistRequest) async {
        let moment = now()
        guard let messages, let text = offerText(for: entry, now: moment) else {
            toasts?.show(Self.text(.chatFailed), kind: .problem)
            return
        }
        let outcome = await messages.send(
            text: text, to: nil, phoneE164: entry.phone, template: "waitlistOffer",
            preferred: business?.preferredChannel ?? .whatsapp, now: moment
        )
        switch outcome {
        case .opened:
            sent.insert(entry.id)
            shareText = nil
            toasts?.announce(Self.text(.chatOpened), haptic: true)
        case .needsShareSheet(let shared):
            shareText = shared
        }
    }

    /// The row leaves at once (I15). No Undo: the server deletes the entry and has no way back.
    func remove(_ entry: WaitlistRequest) {
        sync.removeWaitlistEntry(id: entry.id) { [weak self] _ in
            self?.toasts?.show(WaitlistViewModel.text(.removeFailed), kind: .problem)
        }
        toasts?.show(Self.text(.removed))
    }

    func dismissError() {
        errorMessage = nil
    }

    func refreshAsync() async {
        await sync.syncAsync()
    }

    // MARK: - Words

    private enum Line {
        case offered, offerFailed, chatOpened, chatFailed, removed, removeFailed
    }

    private static func text(_ line: Line) -> String {
        switch line {
        case .offered:
            String(interface: LocalizedStringResource("toast.waitlist.offered", defaultValue: "Time offered"))
        case .offerFailed:
            String(interface: LocalizedStringResource(
                "toast.waitlist.offerFailed", defaultValue: "Couldn't offer this time"
            ))
        case .chatOpened:
            String(interface: LocalizedStringResource("toast.inbox.chatOpened", defaultValue: "Chat opened"))
        case .chatFailed:
            String(interface: LocalizedStringResource("toast.inbox.chatFailed", defaultValue: "Couldn't open the chat"))
        case .removed:
            String(interface: LocalizedStringResource(
                "toast.waitlist.removed", defaultValue: "Removed from the waitlist"
            ))
        case .removeFailed:
            String(interface: LocalizedStringResource(
                "toast.waitlist.removeFailed", defaultValue: "Couldn't remove them from the waitlist"
            ))
        }
    }
}
