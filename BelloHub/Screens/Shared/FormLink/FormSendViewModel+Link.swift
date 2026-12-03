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

    func loadAddressAsync() async {
        guard let link, linkState?.isOpen == true, !isLoadingAddress else { return }
        isLoadingAddress = true
        defer { isLoadingAddress = false }
        do {
            address = try await links.address(of: link)
            errorMessage = nil
        } catch {
            errorMessage = Self.text(for: error)
        }
    }

    func copy() {
        guard let link, let address else { return }
        clipboard.write(address.url.absoluteString)
        copiedAt = now()
        Task { await links.markShared(link, via: .copy) }
    }

    func share() {
        guard let address else { return }
        sharing = FormLinkShareRequest(url: address.url)
    }

    /// The share sheet closed: recorded only when she really shared (`channel` non-nil).
    func didShare(via channel: FormLinkChannel?) {
        sharing = nil
        guard let channel, let link else { return }
        Task { await links.markShared(link, via: channel) }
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
