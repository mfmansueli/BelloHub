//
//  ClientSendViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UIKit

/// Sending to one client (D179): her chat opens with the text, the app she used is remembered, the share sheet is the
/// way when there is no chat to open, and every send says how it left.
@MainActor
@Suite("ClientSendViewModel")
struct ClientSendViewModelTests {
    private let phone = "+5511981234410"

    private func makeSender(
        _ chat: FakeMessageSender = FakeMessageSender(), memory: SendQueueService? = nil,
        region: MessagingChannel = .whatsapp
    ) -> ClientSendViewModel {
        ClientSendViewModel(
            messages: MessageService(repository: InMemoryClientRecordRepository(), sender: chat), memory: memory,
            region: region, template: "test", now: { TestClock.now }
        )
    }

    private func makeMemory() -> (SendQueueService, String) {
        let suite = "test.clientSend.\(UUID().uuidString)"
        return (SendQueueService(vault: VaultService(repository: InMemoryClientRecordRepository())), suite)
    }

    @Test("Her WhatsApp chat opens with the text; the send says WhatsApp and the app is remembered for her")
    func opensWhatsApp() async {
        let chat = FakeMessageSender()
        let (memory, suite) = makeMemory()
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let sender = makeSender(chat, memory: memory)
        var sent: [ClientSendChannel] = []
        sender.onSent = { sent.append($0) }
        let client = ClientSendRecipient(clientID: makeID(1), phoneE164: phone)
        #expect(sender.main(for: client) == .chat(.whatsapp))
        #expect(sender.otherChat(for: client) == .messages)
        await sender.sendAsync("Hi Ana", to: client)
        #expect(chat.opened.map(\.absoluteString) == ["https://wa.me/5511981234410?text=Hi%20Ana"])
        #expect(sent == [.whatsApp] && sender.shareText == nil)
        #expect(memory.channel(for: makeID(1)) == .whatsapp)
    }

    @Test("Another way: Messages first, and then Messages is her way with this client")
    func otherWaySMS() async {
        let chat = FakeMessageSender()
        let (memory, suite) = makeMemory()
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let sender = makeSender(chat, memory: memory)
        let client = ClientSendRecipient(clientID: makeID(2), phoneE164: phone)
        await sender.sendAsync("Hi", to: client, via: .messages)
        #expect(chat.opened.first?.scheme == "sms")
        #expect(sender.main(for: client) == .chat(.messages), "next time SMS comes first")
        #expect(sender.otherChat(for: client) == .whatsapp)
    }

    @Test("Where people text, Messages is the main button for a client with no habit yet")
    func regionMessages() {
        let sender = makeSender(region: .messages)
        #expect(sender.main(for: ClientSendRecipient(clientID: nil, phoneE164: phone)) == .chat(.messages))
    }

    @Test("No number: the share sheet is the main way, with no other chat offered; closing it sends nothing")
    func noNumber() async {
        let chat = FakeMessageSender()
        let sender = makeSender(chat)
        var sent: [ClientSendChannel] = []
        sender.onSent = { sent.append($0) }
        let client = ClientSendRecipient(clientID: makeID(3), phoneE164: nil)
        #expect(sender.main(for: client) == .shareSheet && sender.otherChat(for: client) == nil)
        await sender.sendAsync("Hi", to: client)
        #expect(chat.opened.isEmpty && sender.shareText == "Hi")
        sender.shareFinished(nil)
        #expect(sent.isEmpty && sender.shareText == nil)
        sender.share("Hi")
        sender.shareFinished(.whatsApp)
        #expect(sent == [.whatsApp], "WhatsApp picked in the share sheet still says WhatsApp")
    }

    @Test("Neither chat app opens: said in place, and the share sheet becomes the main way, never a surprise popup")
    func chatsFail() async {
        let chat = FakeMessageSender()
        chat.whatsAppInstalled = false
        chat.messagesAvailable = false
        let sender = makeSender(chat)
        var sent: [ClientSendChannel] = []
        sender.onSent = { sent.append($0) }
        let client = ClientSendRecipient(clientID: makeID(4), phoneE164: phone)
        await sender.sendAsync("Hi", to: client)
        #expect(sender.chatsFailed && sender.shareText == nil && sent.isEmpty)
        #expect(sender.main(for: client) == .shareSheet)
    }

    @Test("Without the app's message service (a preview) only the share sheet is offered")
    func withoutService() {
        let sender = ClientSendViewModel(messages: nil, memory: nil, template: "test")
        #expect(sender.main(for: ClientSendRecipient(clientID: nil, phoneE164: phone)) == .shareSheet)
    }

    @Test("The share sheet's answer: WhatsApp, a copy, or another app")
    func shareSheetChannel() {
        #expect(MessageShareSheet.channel(for: .copyToPasteboard) == .copied)
        #expect(MessageShareSheet.channel(for: .init("net.whatsapp.WhatsApp.ShareExtension")) == .whatsApp)
        #expect(MessageShareSheet.channel(for: .mail) == .otherApp)
        #expect(MessageShareSheet.channel(for: nil) == .otherApp)
    }
}
