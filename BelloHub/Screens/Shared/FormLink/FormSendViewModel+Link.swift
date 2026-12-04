//
//  FormSendViewModel+Link.swift
//  BelloHub
//

import Foundation

/// The link on the status: its address, sharing, turning it off and the answer it brought.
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

    /// The address with the sentence that tells the client what it is; what Share and Copy send.
    var message: ClientLinkMessage? {
        guard let link, let address, let client else { return nil }
        return FormLinkMessage.message(
            FormLinkMessage.Input(
                clientName: client.name, professionalName: professionalName, formTitle: link.title,
                isHealth: link.target.isHealth, link: address.url
            ), localization: messageLocalization
        )
    }

    /// The sentence that will go with the link, before there is one.
    var messageSentence: String? {
        guard let client, let selected else { return nil }
        return FormLinkMessage.sentence(
            clientName: client.name, professionalName: professionalName, formTitle: selected.title ?? "",
            isHealth: selected.target.isHealth, localization: messageLocalization
        )
    }

    func copy() {
        guard let link, let message else { return }
        clipboard.write(message.text)
        copiedAt = now()
        Task { await recordShare(of: link, via: .copy) }
    }

    func share() {
        guard let message else { return }
        sharing = FormLinkShareRequest(message: message)
    }

    /// The share sheet closed: recorded only when she really shared (`channel` non-nil).
    func didShare(via channel: FormLinkChannel?) {
        sharing = nil
        guard let channel, let link else { return }
        Task { await recordShare(of: link, via: channel) }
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
        answer = FormLinkAnswer(clientID: link.clientID, answerID: answerID, isHealth: link.target.isHealth)
    }
}
