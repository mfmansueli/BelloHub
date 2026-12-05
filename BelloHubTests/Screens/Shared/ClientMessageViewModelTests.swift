//
//  ClientMessageViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientMessageViewModel")
@MainActor
struct ClientMessageViewModelTests {
    private struct Rig {
        let model: ClientMessageViewModel
        let messages: MessageService
        let sender: FakeMessageSender
        let world: CalendarWorld
    }

    private func makeRig(
        kind: ClientMessageRequest.Kind = .winBack, client: Client? = nil,
        sender: FakeMessageSender = FakeMessageSender(), onlineBooking: FakeOnlineBookingSwitching? = nil
    ) async throws -> Rig {
        let world = try await CalendarWorld.make()
        let target = client ?? world.ana
        let messages = MessageService(vault: world.vault, sender: sender)
        let model = ClientMessageViewModel(
            request: ClientMessageRequest(clientID: target.id, kind: kind), appointments: world.appointments,
            vault: world.vault, profile: world.profile, setup: world.bookingSetup, messages: messages,
            onlineBooking: onlineBooking, now: { TestClock.now }
        )
        return Rig(model: model, messages: messages, sender: sender, world: world)
    }

    @Test("It loads the client and prepares the text from her last visit")
    func loads() async throws {
        let rig = try await makeRig()
        try await rig.world.appointments.book(
            makeVisit(
                clientID: rig.world.ana.id, start: TestClock.days(-90), status: .completed, serviceName: "Peeling"
            )
        )

        await rig.model.loadAsync()

        #expect(rig.model.client?.name == "Ana Costa")
        #expect(rig.model.draft.contains("Hi Ana"))
        #expect(rig.model.draft.contains("Peeling"))
        #expect(!rig.model.isLoading && rig.model.errorMessage == nil)
        #expect(rig.model.hasNumber && rig.model.canOpen)
    }

    @Test("Her own reply signs with the name of her business, never with the raw word")
    func signsWithBusiness() async throws {
        let rig = try await makeRig()
        let own = QuickReply(
            id: BuiltInQuickReply.comeBack.id, builtInKey: "comeBack", title: "Come back soon",
            text: "Hi {name}!\n{business}", position: 5, updatedAt: TestClock.now
        )
        try await rig.world.bookingSetup.saveQuickReply(own)

        await rig.model.loadAsync()

        let name = try #require(rig.world.profile.profile?.publicName)
        #expect(!name.isEmpty && rig.model.draft == "Hi Ana!\n\(name)")
    }

    @Test("Opening sends what she wrote, not the prepared text, and logs only the kind")
    func opensTheEditedText() async throws {
        let rig = try await makeRig()
        await rig.model.loadAsync()
        rig.model.draft = "Hi Ana, my own words"

        await rig.model.openAsync()

        #expect(rig.model.outcome == .opened(.whatsapp))
        #expect(rig.sender.opened.first?.absoluteString.hasPrefix("https://wa.me/5511981234410?text=Hi%20Ana") == true)
        #expect(rig.messages.recentlyOpened[rig.world.ana.id] == TestClock.now)
        let logs = try await rig.world.repository.messageLogs(for: rig.world.ana.id)
        #expect(logs.map(\.template) == ["winBack"])
    }

    @Test("A client without a number gets the share sheet with the text")
    func noNumber() async throws {
        let rig = try await makeRig(client: nil)
        let beatriz = rig.world.beatriz
        let model = ClientMessageViewModel(
            request: ClientMessageRequest(clientID: beatriz.id, kind: .birthday), appointments: rig.world.appointments,
            vault: rig.world.vault, profile: rig.world.profile, setup: rig.world.bookingSetup, messages: rig.messages,
            now: { TestClock.now }
        )
        await model.loadAsync()

        #expect(!model.hasNumber)
        await model.openAsync()
        guard case .needsShareSheet(let text)? = model.outcome else {
            Issue.record("expected the share sheet")
            return
        }
        #expect(text.contains("Beatriz"))
    }

    @Test("From the record, her quick replies that need no visit are offered and fill the text (CLI-21)")
    func generalOffersQuickReplies() async throws {
        let rig = try await makeRig(kind: .general)
        await rig.model.loadAsync()

        let reply = try #require(rig.model.replies.first, "no quick reply offered")
        #expect(rig.model.replies.allSatisfy { !$0.text.contains("{time}") && !$0.text.contains("{date}") })
        rig.model.select(reply)

        #expect(rig.model.selectedReplyID == reply.id)
        #expect(!rig.model.draft.isEmpty && !rig.model.draft.contains("{name}"))
    }

    @Test("A reply saved from the list's New reply comes back chosen and fills the text (D108)")
    func adoptsNewReply() async throws {
        let rig = try await makeRig(kind: .general)
        await rig.model.loadAsync()
        let before = Set(rig.world.bookingSetup.quickReplies.map(\.id))
        let position = (rig.world.bookingSetup.quickReplies.map(\.position).max() ?? 0) + 1
        let added = QuickReply(
            id: UUID(), builtInKey: nil, title: "Thank you", text: "Thank you, {name}!", position: position,
            updatedAt: TestClock.now
        )
        try await rig.world.bookingSetup.saveQuickReply(added)

        rig.model.adoptNewReply(since: before)

        #expect(rig.model.replies.contains { $0.id == added.id })
        #expect(rig.model.selectedReplyID == added.id)
        #expect(rig.model.draft.hasPrefix("Thank you,") && !rig.model.draft.contains("{name}"))
    }

    @Test("A reply deleted from the list leaves the list and the choice; the text she has stays hers")
    func deletedReplyLeaves() async throws {
        let rig = try await makeRig(kind: .general)
        await rig.model.loadAsync()
        let added = QuickReply(
            id: UUID(), builtInKey: nil, title: "Thank you", text: "Thank you, {name}!", position: 99,
            updatedAt: TestClock.now
        )
        let before = Set(rig.world.bookingSetup.quickReplies.map(\.id))
        try await rig.world.bookingSetup.saveQuickReply(added)
        rig.model.adoptNewReply(since: before)
        let text = rig.model.draft

        try await rig.world.bookingSetup.deleteQuickReply(id: added.id)
        rig.model.replyDeleted(added.id)

        #expect(!rig.model.replies.contains { $0.id == added.id })
        #expect(rig.model.selectedReplyID == nil)
        #expect(rig.model.draft == text)
    }

    @Test("Deleted from its editor, the chosen reply is dropped when the editor closes")
    func deletedInEditor() async throws {
        let rig = try await makeRig(kind: .general)
        await rig.model.loadAsync()
        let added = QuickReply(
            id: UUID(), builtInKey: nil, title: "Thank you", text: "Thank you, {name}!", position: 99,
            updatedAt: TestClock.now
        )
        let before = Set(rig.world.bookingSetup.quickReplies.map(\.id))
        try await rig.world.bookingSetup.saveQuickReply(added)
        rig.model.adoptNewReply(since: before)

        try await rig.world.bookingSetup.deleteQuickReply(id: added.id)
        rig.model.adoptNewReply(since: Set(rig.world.bookingSetup.quickReplies.map(\.id)).union([added.id]))

        #expect(rig.model.selectedReplyID == nil)
    }

    @Test("Closing the editor without saving keeps the reply she had")
    func keepsReplyWithoutSave() async throws {
        let rig = try await makeRig(kind: .general)
        await rig.model.loadAsync()
        let reply = try #require(rig.model.replies.first)
        rig.model.select(reply)

        rig.model.adoptNewReply(since: Set(rig.world.bookingSetup.quickReplies.map(\.id)))

        #expect(rig.model.selectedReplyID == reply.id)
    }

    @Test("An empty message cannot be opened")
    func emptyDraft() async throws {
        let rig = try await makeRig()
        await rig.model.loadAsync()
        rig.model.draft = "  \n "

        #expect(!rig.model.canOpen)
        await rig.model.openAsync()
        #expect(rig.model.outcome == nil)
        #expect(rig.sender.opened.isEmpty)
    }

    @Test("A client who no longer exists is reported as missing")
    func missing() async throws {
        let world = try await CalendarWorld.make()
        let model = ClientMessageViewModel(
            request: ClientMessageRequest(clientID: UUID(), kind: .winBack), appointments: world.appointments,
            vault: world.vault, profile: world.profile, setup: world.bookingSetup,
            messages: MessageService(vault: world.vault, sender: FakeMessageSender())
        )

        await model.loadAsync()

        #expect(model.isMissing && model.client == nil && !model.isLoading)
    }

    @Test("A vault that cannot be read is an error with a message")
    func unreadable() async throws {
        let world = try await CalendarWorld.make()
        let vault = VaultService(repository: nil)
        let model = ClientMessageViewModel(
            request: ClientMessageRequest(clientID: world.ana.id, kind: .winBack),
            appointments: AppointmentService(vault: vault), vault: vault, profile: world.profile,
            setup: world.bookingSetup, messages: MessageService(vault: vault, sender: FakeMessageSender())
        )

        await model.loadAsync()

        #expect(model.errorMessage != nil && !model.isLoading)
    }

    @Test("A client paused for no-shows gets the text without the booking page; Start the count again brings it back")
    func pausedClient() async throws {
        let switching = FakeOnlineBookingSwitching()
        let rig = try await makeRig(onlineBooking: switching)
        var setup = rig.world.bookingSetup.setup
        setup.slug = "maria-silva"
        setup.noShow = NoShowPolicy(isOn: true, limit: 1, action: .pauseOnline, lateCancelCounts: false,
                                    countingMonths: 12)
        try await rig.world.bookingSetup.saveSetup(setup)
        try await rig.world.repository.save(
            makeVisit(clientID: rig.world.ana.id, start: TestClock.days(-10), status: .noShow, serviceName: "Peeling")
        )

        await rig.model.loadAsync()

        #expect(rig.model.pause == .noShowLimit)
        #expect(rig.model.showsPause)
        #expect(!rig.model.draft.contains("maria-silva"), "a paused client is not sent the booking page")

        await rig.model.liftPauseAsync()

        #expect(rig.model.pause == nil)
        #expect(rig.model.draft.contains("maria-silva"), "the link is back once the count starts again")
        #expect(switching.allowedAgain == [rig.world.ana.phoneE164].compactMap { $0 })
        let saved = try await rig.world.repository.client(id: rig.world.ana.id)
        #expect(saved?.noShowCountResetAt == TestClock.now)
    }

    @Test("A client with online booking stopped gets the text without the booking page")
    func stoppedClient() async throws {
        let rig = try await makeRig()
        var setup = rig.world.bookingSetup.setup
        setup.slug = "maria-silva"
        try await rig.world.bookingSetup.saveSetup(setup)
        var ana = rig.world.ana
        ana.onlineBookingStopped = true
        _ = try await rig.world.repository.save(ana)

        await rig.model.loadAsync()

        #expect(rig.model.pause == .stopped)
        #expect(!rig.model.draft.contains("maria-silva"))
    }
}
