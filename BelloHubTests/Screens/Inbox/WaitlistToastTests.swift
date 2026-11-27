//
//  WaitlistToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What 2.9 says after each action (TS-04, I11 to I15), with a real `ToastService` and a recording announcer: the two
/// false successes (a refused chosen time closing the sheet, a share card counted as sent) are gone.
@MainActor
@Suite("WaitlistViewModel toasts")
struct WaitlistToastTests {
    private let cancelled = makeIncomingBooking(id: "bk-c", status: .cancelledByClient, daysAhead: 3, hour: 15)

    private func makeModel(
        toasts: ToastRig,
        waitlist: [WaitlistRequest] = [makeWaitlistRequest(id: "a", daysAgo: 5), makeWaitlistRequest(id: "b")],
        sender: FakeMessageSender = FakeMessageSender()
    ) async -> (WaitlistViewModel, InboxRig) {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [cancelled], waitlist: waitlist))
        await rig.start()
        let log = InMemoryClientRecordRepository(clock: { TestClock.now })
        let model = WaitlistViewModel(
            sync: rig.sync, timeZone: TestClock.saoPaulo, messages: MessageService(repository: log, sender: sender),
            link: BookingLink(slug: "maria"), business: AgendaBusinessContext(profile: nil), toasts: toasts.service,
            now: { TestClock.now }
        )
        return (model, rig)
    }

    /// Nobody's cancelled time fits these days: she offers a time of her choice (HOME-08).
    private var chooser: [WaitlistRequest] {
        [makeWaitlistRequest(id: "z", from: "2026-11-01", until: "2026-11-03")]
    }

    @Test("I11: an offer is said to VoiceOver; a failed one is a problem toast with Try again")
    func offerAnnouncesOrFails() async throws {
        let toasts = ToastRig()
        let (model, rig) = await makeModel(toasts: toasts)
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(entry, now: TestClock.now)
        #expect(toasts.announcer.lines == ["Time offered"])
        #expect(toasts.current == nil, "the row shows it: no pill")

        await rig.repository.setWriteFailure(.unreachable)
        let next = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(next, now: TestClock.now)
        #expect(toasts.current?.kind == .problem)
        #expect(toasts.current?.message == "Couldn't offer this time")
        #expect(toasts.current?.action?.title == .tryAgain)
    }

    @Test("I12: Offer to everyone ends with one sent toast that counts the people")
    func offerAllCounts() async {
        let toasts = ToastRig()
        let (model, rig) = await makeModel(toasts: toasts)
        defer { rig.cleanUp() }
        await model.offerAllAsync(now: TestClock.now)
        #expect(toasts.current?.kind == .sent)
        #expect(toasts.current?.message == "Offered to 2 people")
    }

    @Test("I13: a chosen time the server refused keeps the sheet open, with no toast of success")
    func chosenTimeFailureIsNoSuccess() async throws {
        let toasts = ToastRig()
        let (toasted, rig) = await makeModel(toasts: toasts, waitlist: chooser)
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        let entry = try #require(toasted.board(now: TestClock.now).others.first)
        toasted.beginChoosingTime(for: entry)
        toasted.chosenStart = TestClock.date("2026-11-02 10:00")
        await toasted.offerChosenTimeAsync()
        #expect(toasted.choosingTimeFor == entry, "the sheet stays open")
        #expect(toasted.errorMessage != nil)
        #expect(toasts.current == nil && toasts.announcer.lines.isEmpty)
    }

    @Test("I13: a chosen time that has passed says so in the sheet instead of doing nothing")
    func chosenTimeInThePast() async throws {
        let (model, rig) = await makeModel(toasts: ToastRig(), waitlist: chooser)
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).others.first)
        model.beginChoosingTime(for: entry)
        model.chosenStart = TestClock.now.addingTimeInterval(-3_600)
        await model.offerChosenTimeAsync()
        #expect(model.errorMessage == "That time has passed. Choose a later one.")
        #expect(model.choosingTimeFor == entry)
        #expect(await rig.repository.offers.isEmpty)
    }

    @Test("I13: a chosen time the server held closes the sheet and toasts on the screen beneath")
    func chosenTimeHeldToasts() async throws {
        let toasts = ToastRig()
        let (model, rig) = await makeModel(toasts: toasts, waitlist: chooser)
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).others.first)
        model.beginChoosingTime(for: entry)
        model.chosenStart = TestClock.date("2026-11-02 10:00")
        await model.offerChosenTimeAsync()
        #expect(model.choosingTimeFor == nil)
        #expect(toasts.current?.message == "Time offered" && toasts.current?.kind == .sent)
    }

    @Test("I14: only the share card showed, so the offer is not marked sent and nothing says a chat opened")
    func shareSheetIsNotSent() async throws {
        let toasts = ToastRig()
        let sender = FakeMessageSender()
        sender.whatsAppInstalled = false
        sender.messagesAvailable = false
        let (model, rig) = await makeModel(toasts: toasts, sender: sender)
        defer { rig.cleanUp() }
        let entry = try #require(model.board(now: TestClock.now).offerable.first)
        await model.offerAsync(entry, now: TestClock.now)
        await model.sendAsync(entry)
        #expect(!model.sent.contains(entry.id), "Send stays Send")
        #expect(model.shareText != nil)
        #expect(toasts.announcer.lines == ["Time offered"], "no 'Chat opened'")
    }

    @Test("I15: removing somebody toasts; a removal the server refuses for good says so and is not 2.10's error")
    func removeToastsAndRefusal() async throws {
        let toasts = ToastRig()
        let (model, rig) = await makeModel(toasts: toasts)
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.rejected)
        let entry = try #require(model.board(now: TestClock.now).forThatDay.first)
        model.remove(entry)
        #expect(await Wait.untilMain(timeout: .seconds(5)) { toasts.current?.kind == .problem })
        #expect(toasts.current?.message == "Couldn't remove them from the waitlist")
        #expect(rig.sync.lastFailure == nil, "the request screens' error line is not this")
    }
}
