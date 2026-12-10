//
//  FormSendDirectTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D179: a form link goes straight to the client's chat (WhatsApp, else Messages) in the touch that makes it, and the
/// link keeps how it left, so its status says "Shared on WhatsApp", "Shared by SMS", shared or copied (D132).
@MainActor
@Suite("FormSend direct send")
struct FormSendDirectTests {
    private struct Rig {
        let links: FormLinkService
        let vault: VaultService
        let forms: FakeFormVersions
        let suite: String
        let ana: Client

        func clean() { UserDefaults.standard.removePersistentDomain(forName: suite) }
    }

    private func makeRig() async throws -> Rig {
        let inbox = FakeInboxRepository()
        await inbox.setFormLinkNow(formsNow)
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let ana = makeClient(id: makeID(500), name: "Ana")
        _ = try await #require(vault.repository).save(ana)
        let suite = "test.formSendDirect.\(UUID().uuidString)"
        let queue = OutboundQueue(
            repository: inbox, defaults: UserDefaults(suiteName: suite) ?? .standard, now: { formsNow },
            retryDelays: [.seconds(600)], sleeper: { try await Task.sleep(for: $0) }
        )
        queue.start(userID: "pro-1")
        let forms = FakeFormVersions(hasPro: true)
        let links = FormLinkService(vault: vault, inbox: inbox, queue: queue, now: { formsNow })
        links.forms = forms
        return Rig(links: links, vault: vault, forms: forms, suite: suite, ana: ana)
    }

    private func makeViewModel(_ rig: Rig, clientID: UUID, sender: ClientSendViewModel? = nil) -> FormSendViewModel {
        FormSendViewModel(
            clientID: clientID, formID: makeID(1), links: rig.links, vault: rig.vault, forms: rig.forms,
            locale: Locale(identifier: "en"), clipboard: FakeClipboard(), sender: sender, now: { formsNow }
        )
    }

    private func makeSender(_ chat: FakeMessageSender, _ memory: SendQueueService) -> ClientSendViewModel {
        ClientSendViewModel(
            messages: MessageService(repository: InMemoryClientRecordRepository(), sender: chat), memory: memory,
            template: FormSendViewModel.messageTemplate, now: { formsNow }
        )
    }

    @Test("With a number the link opens her WhatsApp chat in the same touch, and the link says so (D179)")
    func directToWhatsApp() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let phone = Client(id: makeID(501), name: "Bia Lima", phoneE164: "+5511981234410", createdAt: formsNow)
        _ = try await #require(rig.vault.repository).save(phone)
        let chat = FakeMessageSender()
        let memory = SendQueueService(vault: rig.vault)
        let viewModel = makeViewModel(rig, clientID: phone.id, sender: makeSender(chat, memory))
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        #expect(viewModel.phase == .choosing, "her chat opens from the list: no link-ready screen on the way (D220)")
        let opened = try #require(chat.opened.first)
        #expect(opened.absoluteString.hasPrefix("https://wa.me/5511981234410?text="), "her own chat, text ready")
        #expect(viewModel.sender.shareText == nil, "no share sheet on the way")
        #expect(await Wait.untilMain { viewModel.link?.sharedVia == .whatsApp })
        #expect(viewModel.steps.contains { $0.kind == .shared(.whatsApp) })
        #expect(memory.channel(for: phone.id) == .whatsapp, "the app she used with her is remembered")
        #expect(await Wait.untilMain { viewModel.hasSent }, "the chat opened: the sheet closes, no link-ready screen")
        #expect(viewModel.context == .record)
    }

    @Test("From Forms, picking who it is for makes the link and opens her chat at once (F6-para, D220)")
    func whoIsItFor() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let phone = Client(id: makeID(503), name: "Bia Lima", phoneE164: "+5511981234410", createdAt: formsNow)
        _ = try await #require(rig.vault.repository).save(phone)
        let chat = FakeMessageSender()
        let memory = SendQueueService(vault: rig.vault)
        let viewModel = FormSendViewModel(
            clientID: nil, formID: makeID(1), links: rig.links, vault: rig.vault, forms: rig.forms,
            locale: Locale(identifier: "en"), clipboard: FakeClipboard(), sender: makeSender(chat, memory),
            now: { formsNow }
        )
        await viewModel.loadAsync()
        #expect(viewModel.context == .forms && viewModel.phase == .choosingClient)
        viewModel.pick(phone)
        #expect(await Wait.untilMain { chat.opened.first != nil }, "her chat opens without a second button")
        #expect(await Wait.untilMain { viewModel.hasSent })
    }

    @Test("No WhatsApp: Messages opens instead, the link says SMS, and SMS comes first next time")
    func directToMessages() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let phone = Client(id: makeID(502), name: "Bia Lima", phoneE164: "+5511981234410", createdAt: formsNow)
        _ = try await #require(rig.vault.repository).save(phone)
        let chat = FakeMessageSender()
        chat.whatsAppInstalled = false
        let memory = SendQueueService(vault: rig.vault)
        let viewModel = makeViewModel(rig, clientID: phone.id, sender: makeSender(chat, memory))
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        #expect(chat.opened.last?.scheme == "sms")
        #expect(await Wait.untilMain { viewModel.link?.sharedVia == .sms })
        #expect(viewModel.sender.main(for: viewModel.recipient) == .chat(.messages))
    }

    @Test("No chat app opened: the link's status shows, with nothing marked shared and the sheet still open")
    func noChatShowsTheStatus() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let phone = Client(id: makeID(504), name: "Bia Lima", phoneE164: "+5511981234410", createdAt: formsNow)
        _ = try await #require(rig.vault.repository).save(phone)
        let chat = FakeMessageSender()
        chat.whatsAppInstalled = false
        chat.messagesAvailable = false
        let memory = SendQueueService(vault: rig.vault)
        let viewModel = makeViewModel(rig, clientID: phone.id, sender: makeSender(chat, memory))
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        let link = try #require(viewModel.link)
        #expect(viewModel.phase == .link(link.id), "the status says it was not sent, with Another way")
        #expect(viewModel.sender.chatsFailed)
        #expect(link.sharedVia == nil && viewModel.linkState == .created, "nothing left this iPhone")
        #expect(viewModel.message != nil, "the message is ready for Another way")
        #expect(!viewModel.hasSent)
    }

    @Test("Through the share sheet: a copy is a copy, closing it records nothing")
    func shareSheetRecording() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id)
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        #expect(viewModel.sender.shareText != nil)
        #expect(!viewModel.hasSent, "the share sheet is up: the sheet stays")
        viewModel.sender.shareFinished(.copied)
        #expect(await Wait.untilMain { viewModel.linkState == .copied })
        let text = try #require(viewModel.message?.text)
        viewModel.sender.share(text)
        viewModel.sender.shareFinished(.otherApp)
        #expect(await Wait.untilMain { viewModel.link?.sharedVia == .shareSheet })
    }
}
