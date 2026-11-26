//
//  WaitlistViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("WaitlistViewModel")
struct WaitlistViewModelTests {
    private let cancelled = makeIncomingBooking(id: "bk-c", status: .cancelledByClient, daysAhead: 3, hour: 15)
    /// What `FakeInboxRepository` answers: the server holds an offer for three hours.
    private static let heldUntil = TestClock.now.addingTimeInterval(3 * 3_600)

    private func makeModel(
        waitlist: [WaitlistRequest] = [makeWaitlistRequest(id: "a", daysAgo: 5), makeWaitlistRequest(id: "b")]
    ) async -> (WaitlistViewModel, InboxRig) {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [cancelled], waitlist: waitlist))
        await rig.start()
        // The fixed clock: a chosen time is checked against the model's own "now" (HOME-08).
        return (WaitlistViewModel(sync: rig.sync, timeZone: TestClock.saoPaulo, now: { TestClock.now }), rig)
    }

    @Test("Offering sends the open time's service and start, and the person shows as offered")
    func offer() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(entry, now: TestClock.now)
        let sent = try #require(await rig.repository.offers.first)
        #expect(sent.waitlistId == "a" && sent.serviceId == "svc-glow" && sent.startsAt == cancelled.startsAt)
        #expect(model.result(for: entry, now: TestClock.now) == .offered(until: Self.heldUntil, holdKey: "hold"))
        #expect(!model.canSend, "without her booking address there is no link to send")
        #expect(model.board(now: TestClock.now).offerable.map(\.id) == ["b"], "an offered person is not offerable")
    }

    @Test("Send opens WhatsApp with the offer and its one-time link, after the server held the time")
    func sendOffer() async throws {
        let repository = FakeInboxRepository(bookings: [cancelled], waitlist: [makeWaitlistRequest(id: "a")])
        let rig = InboxRig(repository: repository)
        await rig.start()
        defer { rig.cleanUp() }
        let sender = FakeMessageSender()
        let log = InMemoryClientRecordRepository(clock: { TestClock.now })
        let model = WaitlistViewModel(
            sync: rig.sync, timeZone: TestClock.saoPaulo, messages: MessageService(repository: log, sender: sender),
            link: BookingLink(slug: "maria"), business: AgendaBusinessContext(profile: nil), now: { TestClock.now }
        )
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        #expect(model.canSend)
        #expect(model.offerText(for: entry, now: TestClock.now) == nil, "nothing to send before the server held it")
        await model.offerAsync(entry, now: TestClock.now)
        let text = try #require(model.offerText(for: entry, now: TestClock.now))
        #expect(text.hasSuffix("\nhttps://bellohub.app/maria/time?offer=hold"))
        await model.sendAsync(entry)
        let opened = try #require(sender.opened.first?.absoluteString)
        #expect(opened.hasPrefix("https://wa.me/551190001?text="))
        #expect(opened.contains(MessageLinks.encoded("https://bellohub.app/maria/time?offer=hold")))
        #expect(model.sent.contains("a") && model.shareText == nil)
    }

    @Test("HOME-05: an offer outlives the screen; Send works from a new visit of it until the hold expires")
    func offerSurvivesLeaving() async throws {
        let (first, rig) = await makeModel()
        defer { rig.cleanUp() }
        let entry = try #require(first.board(now: TestClock.now).offerable.first)
        await first.offerAsync(entry, now: TestClock.now)

        let again = WaitlistViewModel(
            sync: rig.sync, timeZone: TestClock.saoPaulo, messages: MessageService(
                repository: InMemoryClientRecordRepository(clock: { TestClock.now }), sender: FakeMessageSender()
            ),
            link: BookingLink(slug: "maria"), business: AgendaBusinessContext(profile: nil), now: { TestClock.now }
        )
        let offered = try #require(again.board(now: TestClock.now).forThatDay.first { $0.id == entry.id })
        #expect(again.result(for: offered, now: TestClock.now) == .offered(until: Self.heldUntil, holdKey: "hold"))
        let text = try #require(again.offerText(for: offered, now: TestClock.now))
        #expect(text.hasSuffix("\nhttps://bellohub.app/maria/time?offer=hold"))
        #expect(!again.canOfferAgain(offered, now: TestClock.now), "the hold still runs")

        let later = Self.heldUntil.addingTimeInterval(60)
        #expect(again.result(for: offered, now: later) == nil && again.offerText(for: offered, now: later) == nil)
        #expect(again.canOfferAgain(offered, now: later), "the hold ran out without a booking: Offer again")
    }

    @Test("HOME-05: Offer again sends a new offer once the earlier hold expired")
    func offerAgain() async throws {
        let cancelledLater = makeIncomingBooking(id: "bk-c", status: .cancelledByClient, daysAhead: 3, hour: 15)
        var offered = makeWaitlistRequest(id: "a", daysAgo: 5)
        offered.status = .offered
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [cancelledLater], waitlist: [offered]))
        await rig.start()
        defer { rig.cleanUp() }
        let model = WaitlistViewModel(sync: rig.sync, timeZone: TestClock.saoPaulo)
        let entry = try #require(model.board(now: TestClock.now).forThatDay.first)
        #expect(model.canOfferAgain(entry, now: TestClock.now), "no hold is known on this iPhone")
        await model.offerAsync(entry, now: TestClock.now)
        #expect(await rig.repository.offers.map(\.waitlistId) == ["a"])
        #expect(model.result(for: entry, now: TestClock.now) == .offered(until: Self.heldUntil, holdKey: "hold"))
    }

    @Test("HOME-08: the offer carries the person's own service")
    func offersOwnService() async throws {
        var brows = makeWaitlistRequest(id: "a")
        brows.serviceId = "svc-brows"
        brows.serviceName = "Brows"
        let (model, rig) = await makeModel(waitlist: [brows])
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(entry, now: TestClock.now)
        #expect(await rig.repository.offers.first?.serviceId == "svc-brows")
        #expect(rig.sync.snapshot.liveOffer(.waitlist, targetID: "a", now: TestClock.now)?.serviceName == "Brows")
    }

    @Test("HOME-08: somebody no open time fits can be offered a time she chooses")
    func choosesTime() async throws {
        let (model, rig) = await makeModel(
            waitlist: [makeWaitlistRequest(id: "z", from: "2026-11-01", until: "2026-11-03")]
        )
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).others.first)
        #expect(model.match(for: entry, now: TestClock.now) == nil)
        #expect(model.canChooseTime(for: entry, now: TestClock.now))
        model.beginChoosingTime(for: entry)
        #expect(model.choosingTimeFor == entry)
        let start = TestClock.date("2026-11-02 10:00")
        model.chosenStart = start
        await model.offerChosenTimeAsync()
        let sent = try #require(await rig.repository.offers.first)
        #expect(sent.waitlistId == "z" && sent.startsAt == start && sent.serviceId == "svc-glow")
        #expect(model.choosingTimeFor == nil, "the sheet closes once the server holds the time")
    }

    @Test("HOME-08: a chosen time that is not free says so and keeps the sheet open")
    func chosenTimeTaken() async throws {
        let (model, rig) = await makeModel(
            waitlist: [makeWaitlistRequest(id: "z", from: "2026-11-01", until: "2026-11-03")]
        )
        defer { rig.cleanUp() }
        await rig.repository.setOfferOutcome(.slotTaken)
        let entry = try #require(model.board(now: TestClock.now).others.first)
        model.beginChoosingTime(for: entry)
        model.chosenStart = TestClock.date("2026-11-02 10:00")
        await model.offerChosenTimeAsync()
        #expect(model.errorMessage != nil && model.choosingTimeFor == entry)
        #expect(model.canChooseTime(for: entry, now: TestClock.now), "she can pick another time")
    }

    @Test("Offer to everyone reaches everybody waiting for that day, oldest first")
    func offerAll() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await model.offerAllAsync(now: TestClock.now)
        #expect(await rig.repository.offers.map(\.waitlistId) == ["a", "b"])
    }

    @Test("When the time is taken, the offers stop and the screen says so")
    func slotTaken() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await rig.repository.setOfferOutcome(.slotTaken)
        await model.offerAllAsync(now: TestClock.now)
        #expect(await rig.repository.offers.map(\.waitlistId) == ["a"])
        #expect(model.isTimeTaken)
    }

    @Test("Offline, an offer fails with a message and nothing is marked offered")
    func offline() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(entry, now: TestClock.now)
        #expect(model.errorMessage != nil && model.result(for: entry, now: TestClock.now) == nil)
        #expect(model.offering.isEmpty && rig.sync.snapshot.offers.isEmpty)
        model.dismissError()
        #expect(model.errorMessage == nil)
    }

    @Test("Removing somebody takes them off the list at once and tells the server")
    func remove() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).forThatDay.first)
        model.remove(entry)
        #expect(model.board(now: TestClock.now).forThatDay.map(\.id) == ["b"])
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes == ["removeWaitlistEntry:a"] })
    }
}
