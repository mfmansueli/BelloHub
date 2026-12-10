//
//  FormSendViewModel+Link.swift
//  BelloHub
//

import Foundation

/// The link on the status: its address, sending it, turning it off and the answer it brought.
extension FormSendViewModel {
    func loadAddress() {
        Task { await loadAddressAsync() }
    }

    /// The address of the link on the status is on its way.
    var isLoadingAddress: Bool { addressAskedFor != nil && addressAskedFor == link?.id }

    func loadAddressAsync() async {
        guard let link, linkState?.isOpen == true, !isLoadingAddress else { return }
        addressAskedFor = link.id
        defer { if addressAskedFor == link.id { addressAskedFor = nil } }
        do {
            let found = try await links.address(of: link)
            // She went on to another link meanwhile: this address is not that one's.
            guard self.link?.id == link.id else { return }
            address = found
            errorMessage = nil
        } catch {
            guard self.link?.id == link.id else { return }
            errorMessage = Self.text(for: error)
        }
    }

    /// The kind the message log keeps for a form link's chat (`MessageLog.template`).
    static var messageTemplate: String { "formLink" }

    /// Whom the link goes to: her chat opens on her number.
    var recipient: ClientSendRecipient? {
        client.map(ClientSendRecipient.init(client:))
    }

    /// The address with the sentence that tells the client what it is; what the send button and Copy send.
    var message: ClientLinkMessage? {
        guard let link, let address, let client else { return nil }
        return FormLinkMessage.message(
            FormLinkMessage.Input(
                clientName: client.name, professionalName: professionalName, formTitle: link.title,
                isHealth: link.target.isHealth, link: address.url, isConsent: link.isConsent
            ), localization: messageLocalization
        )
    }

    /// The sentence that will go with the link, before there is one.
    var messageSentence: String? {
        guard let client, let selected else { return nil }
        return FormLinkMessage.sentence(
            clientName: client.name, professionalName: professionalName, formTitle: selected.title ?? "",
            isHealth: selected.target.isHealth, isConsent: selected.isConsent, localization: messageLocalization
        )
    }

    func copy() {
        guard let link, let message else { return }
        clipboard.write(message.text)
        copiedAt = now()
        Task { await recordShare(of: link, via: .copy) }
    }

    /// Her chat opened with the link, or she shared or copied it from the share sheet: kept on the link, so its status
    /// says "Shared on WhatsApp", "Shared by SMS", shared or copied (D132). Closing the share sheet records nothing.
    func didSend(_ sent: ClientSendChannel) {
        if !batchLinks.isEmpty {
            batchDidSend(sent)
            return
        }
        guard let link else { return }
        Task {
            await recordShare(of: link, via: FormLinkChannel(sent))
            // A share that was not kept shows its status to say so; otherwise the sheet's work is done (D220).
            if errorMessage == nil { markSent() } else { reveal(link) }
        }
    }

    /// Her chat opens straight from the list, so no "link ready" screen flashes on the way (D220): the link's status
    /// only shows when the chat did not open. When it opened, `didSend` keeps how it left and closes the sheet.
    func openChat(with made: FormLink) async {
        sendingLinkID = made.id
        await loadAddressAsync()
        guard let message else {
            reveal(made)
            return
        }
        await sender.sendAsync(message.text, to: recipient)
        if sender.chatsFailed { reveal(made) }
    }

    /// Kept, or said: the steps under it would go on saying it was not sent.
    func recordShare(of link: FormLink, via channel: FormLinkChannel) async {
        guard await !links.markShared(link, via: channel), self.link?.id == link.id else { return }
        errorMessage = String(interface: LocalizedStringResource("formLink.error.shareNotKept"))
    }

    /// The server refused to turn it off: it still opens.
    var cancellationWasRefused: Bool {
        link.map { links.refusedCancellations.contains($0.id) } ?? false
    }

    func retryCancel() {
        guard let link else { return }
        links.retryCancel(link)
    }

    /// Turns the link on the status off. The status says the truth: ending until the server confirms, then ended.
    func cancelLink() {
        Task { await cancelLinkAsync() }
    }

    func cancelLinkAsync() async {
        guard let link, !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        do throws(FormLinkError) {
            try await links.cancel(link)
            address = nil
            errorMessage = nil
        } catch {
            errorMessage = Self.text(for: error)
        }
    }

    /// The answer the link brought, opened over the sheet's own stack.
    func openAnswer() {
        guard let link, let answerID = link.answerID else { return }
        answer = FormLinkAnswer(
            clientID: link.clientID, answerID: answerID, isHealth: link.target.isHealth, isConsent: link.isConsent
        )
    }
}
