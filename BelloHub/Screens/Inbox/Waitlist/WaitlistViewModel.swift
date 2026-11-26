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
    @ObservationIgnored private let now: @Sendable () -> Date

    init(
        sync: BookingSyncService, timeZone: TimeZone, vault: VaultService? = nil, messages: MessageService? = nil,
        link: BookingLink? = nil, business: AgendaBusinessContext? = nil, freed: WaitlistBoard.OpenTime? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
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

    func offerAsync(_ entry: WaitlistRequest, now: Date = Date()) async {
        guard let open = match(for: entry, now: now) else { return }
        let service = WaitlistBoard.service(for: entry, at: open)
        if await send(offerTo: entry, serviceID: service.id, serviceName: service.name, at: open.startsAt, now: now) {
            takenTimes.insert(open.startsAt)
            takenFor.insert(entry.id)
        }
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

    /// Offers the person's own service at the time she chose; the server says whether it fits her rules.
    func offerChosenTimeAsync() async {
        guard let entry = choosingTimeFor, let serviceID = entry.serviceId, chosenStart > now() else { return }
        let taken = await send(
            offerTo: entry, serviceID: serviceID, serviceName: entry.serviceName ?? "", at: chosenStart, now: now()
        )
        if taken {
            errorMessage = String(interface: LocalizedStringResource("waitlist.chooseTime.taken"))
        } else if errorMessage == nil {
            choosingTimeFor = nil
        }
    }

    /// One offer to the server; true when it said the time is not free.
    private func send(
        offerTo entry: WaitlistRequest, serviceID: String, serviceName: String, at startsAt: Date, now: Date
    ) async -> Bool {
        guard entry.isWaiting || canOfferAgain(entry, now: now), !offering.contains(entry.id) else { return false }
        offering.insert(entry.id)
        errorMessage = nil
        defer { offering.remove(entry.id) }
        do {
            let offer = WaitlistOffer(waitlistId: entry.id, serviceId: serviceID, startsAt: startsAt)
            guard case .slotTaken = try await sync.offer(offer, serviceName: serviceName) else { return false }
            return true
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return false
        }
    }

    /// Offers each person waiting their open time, one after the other; a time the server refused is not offered again.
    func offerAll(now: Date = Date()) {
        Task { await offerAllAsync(now: now) }
    }

    func offerAllAsync(now: Date = Date()) async {
        for entry in board(now: now).offerable where match(for: entry, now: now) != nil {
            guard errorMessage == nil else { return }
            await offerAsync(entry, now: now)
        }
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
    func sendAsync(_ entry: WaitlistRequest) async {
        let moment = now()
        guard let messages, let text = offerText(for: entry, now: moment) else { return }
        let outcome = await messages.send(
            text: text, to: nil, phoneE164: entry.phone, template: "waitlistOffer",
            preferred: business?.preferredChannel ?? .whatsapp, now: moment
        )
        sent.insert(entry.id)
        if case .needsShareSheet(let shared) = outcome { shareText = shared } else { shareText = nil }
    }

    func remove(_ entry: WaitlistRequest) {
        sync.removeWaitlistEntry(id: entry.id)
    }

    func dismissError() {
        errorMessage = nil
    }

    func refreshAsync() async {
        await sync.syncAsync()
    }
}
