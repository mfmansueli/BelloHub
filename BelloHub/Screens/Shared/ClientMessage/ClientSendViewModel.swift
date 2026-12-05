//
//  ClientSendViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The one way a screen sends something to ONE client (D179): her own chat opens with the text and link ready, so she
/// only taps Send. It goes through `MessageService` (WhatsApp, then Messages; the chat is logged) and remembers the
/// app she used with this client in `SendQueueService`, so the next message to her opens the same app first. The
/// share sheet is "Another way", or the main way when there is no number or no chat app opened (`ClientSendPlan`).
/// The app never sends by itself (D14). `ClientSendControls` shows it; a screen that must make the text first (a
/// form's link) owns one and calls `sendAsync` itself.
@MainActor
@Observable
final class ClientSendViewModel {
    /// The text the share sheet shows; non-nil while it is up.
    var shareText: String?
    private(set) var isWorking = false
    /// Neither WhatsApp nor Messages opened on this iPhone: said in place, and the share sheet is the main way.
    private(set) var chatsFailed = false
    /// Called once for each send that left this iPhone, with how it left. The share sheet calls it only when she
    /// really shared.
    @ObservationIgnored var onSent: ((ClientSendChannel) -> Void)?

    @ObservationIgnored private let messages: MessageService?
    @ObservationIgnored private let memory: SendQueueService?
    @ObservationIgnored private let region: MessagingChannel
    /// The kind the message log keeps (`MessageLog.template`), never the text.
    let template: String
    @ObservationIgnored private let now: @Sendable () -> Date

    /// Without `messages` (a preview, a test that does not send) the share sheet is the only way.
    init(
        messages: MessageService?, memory: SendQueueService?, region: MessagingChannel = .whatsapp,
        template: String, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.messages = messages
        self.memory = memory
        self.region = region
        self.template = template
        self.now = now
    }

    // MARK: - Reading

    /// What the main button does for this person.
    func main(for recipient: ClientSendRecipient?) -> ClientSendPlan.Main {
        guard messages != nil, let recipient else { return .shareSheet }
        return ClientSendPlan.main(
            phoneE164: recipient.phoneE164, remembered: recipient.clientID.flatMap { memory?.channel(for: $0) },
            region: region, chatsFailed: chatsFailed
        )
    }

    /// The chat app "Another way" offers; nil when the main button is already the share sheet.
    func otherChat(for recipient: ClientSendRecipient?) -> MessagingChannel? {
        guard case .chat(let channel) = main(for: recipient) else { return nil }
        return ClientSendPlan.other(than: channel)
    }

    // MARK: - Sending

    /// The main button.
    func send(_ text: String, to recipient: ClientSendRecipient?) {
        Task { await sendAsync(text, to: recipient) }
    }

    /// "Another way": this chat app first.
    func send(_ text: String, to recipient: ClientSendRecipient?, via channel: MessagingChannel) {
        Task { await sendAsync(text, to: recipient, via: channel) }
    }

    /// "Another way": the share sheet.
    func share(_ text: String) {
        shareText = text
    }

    /// Opens her chat (`channel`, else what the main button says) with the text ready, or the share sheet when there
    /// is no chat to open.
    func sendAsync(_ text: String, to recipient: ClientSendRecipient?, via channel: MessagingChannel? = nil) async {
        guard !isWorking else { return }
        let plan = channel.map(ClientSendPlan.Main.chat) ?? main(for: recipient)
        guard case .chat(let preferred) = plan, let messages, let recipient else {
            share(text)
            return
        }
        isWorking = true
        defer { isWorking = false }
        let outcome = await messages.send(
            text: text, to: recipient.clientID, phoneE164: recipient.phoneE164, template: template,
            preferred: preferred, now: now()
        )
        switch outcome {
        case .opened(let opened):
            if let clientID = recipient.clientID { memory?.remember(opened, for: clientID) }
            onSent?(ClientSendChannel(opened: opened))
        case .needsShareSheet:
            // Said in place with the share sheet one tap away, never opened as a surprise (D125).
            chatsFailed = true
        }
    }

    /// The share sheet closed: `sent` is how she shared, nil when she closed it without sharing.
    func shareFinished(_ sent: ClientSendChannel?) {
        shareText = nil
        guard let sent else { return }
        onSent?(sent)
    }
}
