//
//  BookingRequestViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of 2.10 BookingRequest: one booking that waits for her yes. The request itself lives in
/// `BookingSyncService` (the server is the source of truth); this screen only reads it and answers through the
/// service, which queues the answer so it reaches the server even when she is offline.
///
/// D61: approving a client she does not have yet registers a new client, so it goes through the registration gate on
/// this iPhone first. When the free registrations are used and there is no plan, Approve opens the paywall instead of
/// sending; once a plan is active (bought or restored there) the approval goes out by itself. A paying professional, or
/// a client she already has, is approved at once.
@MainActor
@Observable
final class BookingRequestViewModel {
    let bookingID: String
    /// "Start the count from zero": sent with the approval when the request waits because of the no-show limit.
    var resetsCount = false
    var isPaywallPresented = false
    /// "Decline this request?": Decline e-mails the client, so it asks first (HOME-04).
    var confirmsDecline = false
    /// D61: approving would register a new client, and the next new client needs the plan.
    private(set) var needsPlan = false
    /// She tapped Approve and the paywall opened: once a plan is active the approval goes out by itself.
    private(set) var approvesAfterPlan = false
    /// Approve was tapped before the gate was read: it is being read now.
    private(set) var isCheckingPlan = false
    /// Her client with the request's phone, for "See history"; nil when the phone is new to her.
    private(set) var historyClientID: UUID?
    /// A30 (D237): the client of the visit the approval made, read once it is on her calendar; the health form step
    /// is for her.
    private(set) var acceptedClientID: UUID?
    /// That client cancels often (`CancelsOftenLookup`): the chip next to the name.
    private(set) var cancelsOften = false

    // "Suggest another time"
    var isSuggestSheetPresented = false
    var suggestedStart = Date()
    private(set) var isSuggesting = false
    private(set) var suggestionErrorMessage: String?

    @ObservationIgnored private let sync: BookingSyncService
    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let link: BookingLink?
    @ObservationIgnored private let registration: (any ClientRegistering)?
    @ObservationIgnored private let subscription: (any SubscriptionStatusProviding)?
    /// The app's toast (TS-04); nil in tests that do not read it.
    @ObservationIgnored private let toasts: ToastService?
    @ObservationIgnored private let now: @Sendable () -> Date
    /// The gate was read for this request; until then Approve reads it first.
    @ObservationIgnored private var checkedGate = false

    /// `link` is her booking page, for the link of a suggested time; nil before she chose an address.
    /// `registration` is the gate (D42, D61) and `subscription` her plan as this iPhone proves it (D59); without them
    /// nothing waits for a plan.
    init(
        bookingID: String, sync: BookingSyncService, vault: VaultService, link: BookingLink? = nil,
        registration: (any ClientRegistering)? = nil, subscription: (any SubscriptionStatusProviding)? = nil,
        toasts: ToastService? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.toasts = toasts
        self.bookingID = bookingID
        self.sync = sync
        self.vault = vault
        self.link = link
        self.registration = registration
        self.subscription = subscription
        self.now = now
    }

    // MARK: - Reading

    var booking: IncomingBooking? { sync.snapshot.booking(id: bookingID) }

    var phase: InboxRequestPhase {
        .booking(booking, isLoading: sync.isLoading, isSending: sync.answering.contains(bookingID))
    }

    /// The "why it waits" notice (`BookingRequestReason`).
    var reason: BookingRequestReason {
        .make(pendingReason: booking?.pendingReason, needsPlan: needsPlan)
    }

    /// Read by the view, so a plan bought or restored in the paywall reaches `planChanged()`.
    var hasActivePlan: Bool { subscription?.hasActivePlan ?? false }

    /// Only a request held by the no-show limit offers to start the count again.
    var offersCountReset: Bool { booking?.pendingReason == .noShowLimit }

    /// "Not verified": the client confirmed on WhatsApp because the e-mail code never came (verify-fallback). nil for a
    /// verified request. Approving works the same; the badge asks her to check the message first.
    var unverifiedBadge: UnverifiedRequestBadge? { booking.flatMap(UnverifiedRequestBadge.make) }

    /// Whether the "why it waits" notice shows (an unverified request without a server reason shows only the badge).
    var showsReason: Bool { booking.map(UnverifiedRequestBadge.showsReason) ?? true }

    /// The answer is saved but the server cannot be reached: it goes out once she is online.
    var isWaitingForNetwork: Bool { sync.queue.waitingOn != nil }

    var errorMessage: String? {
        RefusedAnswer.failure(
            phase: phase, refused: sync.refusedAnswers.contains(bookingID), lastFailure: sync.lastFailure
        ).map { BookingSyncService.text(for: $0) }
    }

    /// S5: her answer came second; the outcome is her other device's (or the client's).
    var answeredElsewhere: Bool {
        RefusedAnswer.answeredElsewhere(phase: phase, refused: sync.refusedAnswers.contains(bookingID))
    }

    /// Open visit and Message <name> once she answered (`RequestNextSteps`). The visit is the one the approval put on
    /// her calendar, known after the next sync.
    var nextSteps: RequestNextSteps {
        guard let booking else { return .none }
        return .make(
            phase: phase, visitID: sync.visitIDs[bookingID], clientID: historyClientID, phone: booking.client.phone
        )
    }

    /// A30 (D237): after she accepted a new client (a phone she did not have), the visit on her calendar and no health
    /// form from the page yet: send the health form. Nil otherwise.
    var healthFormStep: ClientMessageRequest? {
        guard let booking, phase == .accepted, historyClientID == nil, booking.intakeSubmittedAt == nil,
              let visitID = sync.visitIDs[bookingID], let clientID = acceptedClientID
        else { return nil }
        return ClientMessageRequest(clientID: clientID, kind: .healthForm(appointmentID: visitID))
    }

    /// Reads whose visit the approval made (the import keeps a new client's id on the visit).
    func readAcceptedClient() async {
        guard let visitID = sync.visitIDs[bookingID], let repository = vault.repository,
              let visit = try? await repository.appointment(id: visitID)
        else { return }
        acceptedClientID = visit.clientID
    }

    /// The person who asked, for the suggested time's link (D179): her chat opens on the number she typed. Her record
    /// when she is already a client, so the chat is logged and the app used is remembered.
    var requester: ClientSendRecipient? {
        booking.map { ClientSendRecipient(clientID: historyClientID, phoneE164: $0.client.phone) }
    }

    /// "Ana", for "Message Ana".
    var clientFirstName: String {
        let name = booking?.client.name.trimmingCharacters(in: .whitespaces) ?? ""
        return name.split(separator: " ").first.map(String.init) ?? name
    }

    // MARK: - Actions

    func load() {
        Task { await loadAsync() }
    }

    /// Finds her client with the same phone, so the no-show notice can open the history and the chip can show, and
    /// reads the registration gate for a phone that is new to her (D61).
    func loadAsync() async {
        guard let phone = booking?.client.phone.trimmingCharacters(in: .whitespaces), !phone.isEmpty,
              let repository = vault.repository,
              let clients = try? await repository.allClients() else {
            // Nothing to compare the phone with: approving is never held back on a guess.
            checkedGate = booking != nil
            return
        }
        historyClientID = ClientDuplicateRules.client(withPhone: phone, in: clients)?.id
        await readGate()
        guard let clientID = historyClientID, let visits = try? await repository.appointments(for: clientID),
              let zone = booking.flatMap({ TimeZone(identifier: $0.timeZoneID) }) else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let phones = CancelsOftenLookup.phones(
            clients: clients.filter { $0.id == clientID }, appointments: visits, now: now(), calendar: calendar
        )
        cancelsOften = CancelsOftenLookup.cancelsOften(phone: phone, in: phones)
    }

    // MARK: - Suggest another time

    /// HOME-05: the suggested time the server holds for this request, read from the inbox snapshot, so the link can be
    /// sent again after she left the screen, until the hold expires.
    var heldSuggestion: HeldOffer? {
        sync.snapshot.liveOffer(.suggestion, targetID: bookingID, now: now())
    }

    /// The server held the suggested time (the request is declined).
    var isSuggested: Bool { heldSuggestion != nil }

    /// The link the client opens for the suggested time; nil until the server held it, or once the hold expired.
    var suggestionURL: URL? {
        guard let held = heldSuggestion, let link else { return nil }
        return held.url(link: link)
    }

    /// Opens the sheet on the same time a day later, a starting point she changes. "A day later" is a calendar day in
    /// the business zone, so the wall-clock time stays the same across a daylight-saving change.
    func beginSuggestion() {
        guard phase.canAnswer, let booking else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: booking.timeZoneID) ?? .gmt
        suggestedStart = calendar.date(byAdding: .day, value: 1, to: booking.startsAt)
            ?? booking.startsAt.addingTimeInterval(86_400)
        suggestionErrorMessage = nil
        isSuggestSheetPresented = true
    }

    func suggest() {
        Task { await suggestAsync() }
    }

    /// Needs the server's answer at once (the held time and its key): offline it fails and says so.
    func suggestAsync() async {
        guard !isSuggesting, !isSuggested else { return }
        guard suggestedStart > now() else {
            // I05: a time that passed while the sheet was open used to do nothing.
            suggestionErrorMessage = String(interface: LocalizedStringResource(
                "inbox.error.timePassed", defaultValue: "That time has passed. Choose a later one."
            ))
            return
        }
        isSuggesting = true
        suggestionErrorMessage = nil
        defer { isSuggesting = false }
        do {
            if try await sync.suggest(bookingID: bookingID, startsAt: suggestedStart) == .slotTaken {
                suggestionErrorMessage = Self.slotTakenMessage
            }
        } catch {
            suggestionErrorMessage = BookingSyncService.text(for: error)
        }
    }

    private static var slotTakenMessage: String {
        String(interface: LocalizedStringResource(
            "bookingRequest.suggest.slotTaken", defaultValue: "That time is not free. Choose another one."
        ))
    }

    /// Sends the approval, or opens the paywall when it would register a new client the free registrations no longer
    /// cover (D61). Read before the gate is known, it reads it first.
    func approve() {
        guard phase.canAnswer, booking != nil, !isCheckingPlan else { return }
        guard checkedGate || registration == nil else {
            Task { await approveAfterReadingGate() }
            return
        }
        if needsPlan {
            approvesAfterPlan = true
            isPaywallPresented = true
            return
        }
        send()
    }

    /// Decline asks first; the dialog also offers to suggest another time instead.
    func askToDecline() {
        guard phase.canAnswer else { return }
        confirmsDecline = true
    }

    /// She chose "Suggest another time instead" in the decline dialog.
    func suggestInsteadOfDeclining() {
        confirmsDecline = false
        beginSuggestion()
    }

    func decline() {
        guard phase.canAnswer else { return }
        confirmsDecline = false
        approvesAfterPlan = false
        sync.respond(toBooking: bookingID, approve: false)
    }

    /// The plan changed while the screen is open (bought or restored in the paywall): the gate is read again and, if
    /// she was approving, the approval goes out by itself.
    func planChanged() {
        Task { await planChangedAsync() }
    }

    func planChangedAsync() async {
        guard checkedGate else { return }
        await readGate()
        guard approvesAfterPlan, !needsPlan, phase.canAnswer else { return }
        send()
    }

    /// The paywall closed: a plan restored there approves now; without one the request just stays open.
    func paywallClosed() {
        Task {
            await planChangedAsync()
            approvesAfterPlan = false
        }
    }

    func refreshAsync() async {
        await sync.syncAsync()
    }

    /// The answer reached the server (the phase changed on screen): VoiceOver hears it with the success haptic, since
    /// the notice and the next steps already show it (I01, I04). A suggestion also declines: its sheet says it.
    func phaseChanged(from old: InboxRequestPhase, to new: InboxRequestPhase) {
        guard let line = RequestOutcomeAnnouncement.line(
            from: old, to: new, request: .booking, clientHasEmail: booking?.client.email?.isEmpty == false,
            suggested: isSuggested
        ) else { return }
        toasts?.announce(line.text, haptic: true)
    }

    // MARK: - Private

    private func approveAfterReadingGate() async {
        isCheckingPlan = true
        await loadAsync()
        checkedGate = true
        isCheckingPlan = false
        approve()
    }

    /// A phone she already has is no new registration; a new one asks the gate.
    private func readGate() async {
        if historyClientID == nil, let registration {
            needsPlan = await registration.needsPlanForNewClient()
        } else {
            needsPlan = false
        }
        checkedGate = true
    }

    private func send() {
        guard let booking else { return }
        approvesAfterPlan = false
        if offersCountReset, resetsCount {
            sync.resetNoShowCount(phone: booking.client.phone)
            Task { await resetLocalCount() }
        }
        sync.respond(toBooking: bookingID, approve: true)
    }

    /// JOURNEY-10: one count on both sides. The reset sent to her booking page also starts the count on this iPhone
    /// from zero, so No-show history and the next no-show sheet agree with the page. The history itself stays.
    /// I03: a failed write on this iPhone says so, with Try again (the server half is the queue's, shown on Edit
    /// client when it is refused).
    private func resetLocalCount() async {
        guard let clientID = historyClientID, let repository = vault.repository else { return }
        do {
            guard var client = try await repository.client(id: clientID) else { return }
            client.noShowCountResetAt = now()
            _ = try await repository.save(client)
        } catch {
            toasts?.show(
                String(interface: LocalizedStringResource(
                    "toast.bookingRequest.resetFailed", defaultValue: "Couldn't start the count again"
                )),
                kind: .problem,
                action: ToastAction(.tryAgain) { [weak self] in
                    Task { await self?.resetLocalCount() }
                }
            )
        }
    }
}
