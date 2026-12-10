//
//  FormSendViewModel+Batch.swift
//  BelloHub
//

import Foundation

/// The record's Send of several (F8a, D250): she ticks what to send, the health form and the service's consent already
/// ticked when the client needs them, and one message with every link opens her chat once (SMS or the share sheet as
/// the fallback, D179). The links are made first, all of them: when one fails nothing is sent, so her chat never opens
/// with only part of it, and trying again reuses the links already made (`FormLinkService.create` keeps one open link
/// per client and form). One ticked is the one-link message word for word; when its link is already open, its status
/// shows instead of a second message. With several, a link already open goes into the message again: the message is
/// what she chose to send, in one piece (D250).
extension FormSendViewModel {
    // MARK: - Reading

    /// The ticked ones first; "Other" opens the rest.
    var batchChoices: [FormSendChoice] {
        FormSendBatchRules.shown(choices, ticked: startTicked, showsEvery: showsEveryChoice)
    }

    var offersOther: Bool {
        FormSendBatchRules.offersOther(choices, ticked: startTicked, showsEvery: showsEveryChoice)
    }

    /// What started ticked shows alone, with "Other"; else the whole list, "Recently sent" first.
    var showsTickedFirst: Bool {
        isBatch && offersOther
    }

    /// What the message will carry, in the list's order.
    var batchSending: [FormSendChoice] {
        FormSendBatchRules.sending(choices, ticked: ticked)
    }

    func isSuggested(_ choice: FormSendChoice) -> Bool {
        FormSendBatchRules.isSuggested(choice, care: batchCare)
    }

    /// Something is ticked and nothing she must fix first is in the way.
    var canSendBatch: Bool {
        guard client != nil, !batchSending.isEmpty else { return false }
        switch problem {
        case .pageNotOnline, .noHealthForm: return false
        case .offline, .other, nil: return true
        }
    }

    /// The dock's button does something: several to send, or the one link to make.
    var canPressSend: Bool { isBatch ? canSendBatch : canCreateLink }

    /// The message before its links, as the client will read it.
    var batchPreview: String? {
        guard let client, !batchSending.isEmpty else { return nil }
        return FormLinkMessage.several(
            clientName: client.name, professionalName: professionalName,
            items: batchSending.map { FormLinkMessage.Item(
                title: $0.title ?? "", isHealth: $0.target.isHealth, isConsent: $0.isConsent
            ) },
            localization: messageLocalization
        )
    }

    // MARK: - Ticking

    /// One that needs Pro explains itself at once (12D) and stays unticked.
    func toggle(_ choice: FormSendChoice) {
        guard !isWorking else { return }
        guard !choice.needsPro else {
            wantedID = choice.id
            showsPro = true
            return
        }
        ticksChanged = true
        problem = nil
        if ticked.contains(choice.id) { ticked.remove(choice.id) } else { ticked.insert(choice.id) }
    }

    func showEveryChoice() {
        showsEveryChoice = true
    }

    /// A form made from the sheet, or one Pro just opened: ticked, with the whole list in sight.
    func tick(_ id: String) {
        ticked.insert(id)
        ticksChanged = true
        showsEveryChoice = true
    }

    /// Another visit chosen: its service may suggest another consent.
    func visitChanged() {
        Task { await loadTicks() }
    }

    /// What "Before you start" would ask for decides the first ticks; once she changed them they stay hers.
    func loadTicks() async {
        guard isBatch, let clientID else { return }
        let serviceID = visits.first { $0.id == visitID }?.serviceID
        let care = await careReader(vault, clientID, serviceID)
        guard self.clientID == clientID else { return }
        batchCare = care
        guard !ticksChanged else { return }
        ticked = care.map { FormSendBatchRules.ticked(choices, care: $0) } ?? []
        startTicked = ticked
    }

    // MARK: - Sending

    func sendBatch() {
        Task { await sendBatchAsync() }
    }

    func sendBatchAsync() async {
        guard !isWorking, let clientID, let client else { return }
        let sending = batchSending
        guard !sending.isEmpty else { return }
        if sending.contains(where: \.needsPro) {
            showsPro = true
            return
        }
        // One already open is shown instead of sent twice, as on the one-link Send (its status says so).
        if sending.count == 1, let only = sending.first, await links.hasOpenLink(for: clientID, target: only.target) {
            select(only)
            await createLinkAsync()
            return
        }
        isWorking = true
        defer { isWorking = false }
        var made: [(link: FormLink, url: URL)] = []
        do throws(FormLinkError) {
            for choice in sending {
                let link = try await links.create(for: clientID, target: choice.target, visit: chosenVisit)
                made.append((link, try await links.address(of: link).url))
            }
        } catch {
            if error == .needsPro { showsPro = true } else { problem = Self.problem(for: error) }
            return
        }
        problem = nil
        batchLinks = made.map(\.link)
        let text = FormLinkMessage.several(
            clientName: client.name, professionalName: professionalName,
            items: made.map { FormLinkMessage.Item(
                title: $0.link.title, isHealth: $0.link.target.isHealth, isConsent: $0.link.isConsent, link: $0.url
            ) },
            localization: messageLocalization
        )
        await sender.sendAsync(text, to: recipient)
    }

    /// Her chat opened, or she shared from the share sheet: every link it carried is kept as shared, then the sheet
    /// closes. One the vault could not keep is said in place.
    func batchDidSend(_ sent: ClientSendChannel) {
        let sentLinks = batchLinks
        Task {
            var kept = true
            for link in sentLinks {
                let marked = await links.markShared(link, via: FormLinkChannel(sent))
                kept = kept && marked
            }
            if kept {
                markSent()
            } else {
                problem = .other(String(interface: LocalizedStringResource("formLink.error.shareNotKept")))
            }
        }
    }

    // MARK: - Reading the vault

    /// The client's health forms and consents, her forms and the service: a read that fails ticks less, never stops
    /// the sheet.
    static func readCare(vault: VaultService, clientID: UUID, serviceID: UUID?, now: Date) async -> BeforeVisitCare? {
        guard let repository = vault.repository else { return nil }
        let forms = (try? await repository.healthForms(for: clientID)) ?? []
        let records = (try? await repository.consents(for: clientID)) ?? []
        let versions = (try? await repository.customForms()) ?? []
        let templates = (try? await repository.healthFormTemplates()) ?? []
        let services = serviceID == nil ? [] : ((try? await repository.services()) ?? [])
        let input = BeforeVisitCare.Input(
            service: services.first { $0.id == serviceID }, versions: versions, records: records,
            healthAnsweredAt: HealthFormTemplateRules.lastHealthFormDate(forms: forms, records: records),
            reviewMonths: HealthFormTemplateRules.current(of: templates)?.reviewEveryMonths
                ?? HealthFormTemplateRules.defaultReviewMonths
        )
        return BeforeVisitCare.make(input, now: now, calendar: .current)
    }
}
