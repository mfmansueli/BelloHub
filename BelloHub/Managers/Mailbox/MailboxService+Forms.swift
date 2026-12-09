//
//  MailboxService+Forms.swift
//  BelloHub
//

import Foundation

/// The forms that arrive: a health form by its booking (SEC-03, D82) or by an individual form link, and her own forms
/// by their link (D132). The server tied each item to a booking or a link; only her vault knows which client either is.
extension MailboxService {
    func processIntake(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? IntakePayload.decode(plaintext) else { return record(item, .badPayload) }
        guard vault.repository != nil else { return }
        if item.formLinkId != nil || payload.linkId != nil { return await processLinkedIntake(payload, item: item) }
        guard payload.bookingId.isEmpty || payload.bookingId == item.bookingId else { return record(item, .unmatched) }
        do {
            let finding = try await resolver.find(bookingID: item.bookingId, name: payload.clientName)
            guard let clientID = finding.match?.clientID else {
                return record(item, .unmatched, likely: finding.likely?.clientID)
            }
            await importIntake(payload, item: item, clientID: clientID)
        } catch {
            report(error)
        }
    }

    /// Writes the form into `clientID`'s record once, acknowledges it and announces it. True when it is in the record.
    @discardableResult
    func importIntake(
        _ payload: IntakePayload, item: MailboxItem, clientID: UUID, link: FormLink? = nil
    ) async -> Bool {
        guard let repository = vault.repository else { return false }
        do {
            let version: Int
            if let known = payload.formVersion {
                version = known
            } else {
                version = HealthFormTemplateRules.current(of: try await repository.healthFormTemplates())?.version ?? 1
            }
            let form = HealthForm(
                id: UUID(), clientID: clientID, formVersion: version, filledBy: .client,
                isForMinor: payload.isForMinor, signedAt: payload.submittedAt ?? item.createdAt,
                importedFromItemID: item.id, answers: payload.answers, minorName: payload.minorName,
                details: payload.details.isEmpty ? nil : payload.details
            )
            let imported = try await repository.importHealthForm(form)
            if let link {
                // Filed by an earlier try that stopped before it reached the link: the link gets the stored one.
                let earlier = imported ? nil : try await repository.healthForms(for: clientID)
                    .first { $0.importedFromItemID == item.id }
                try await answer(link, with: earlier?.id ?? form.id, at: payload.submittedAt ?? item.createdAt)
            }
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            guard imported else { return true }
            imports.append(HealthFormImport(id: item.id, clientID: clientID, formID: form.id, at: currentDate()))
            persist()
            guard ringsLocally(for: item.id) else { return true }
            await notifier.post(MailboxNotification.healthForm(
                itemID: item.id, clientID: clientID, formID: form.id, prefs: prefs.load(), now: currentDate(),
                calendar: .current
            ))
            return true
        } catch {
            report(error)
            return false
        }
    }

    // MARK: - Form links (D132)

    /// The link the server tied to the item, as this iPhone made it. SEC-03 again: the link id inside the envelope
    /// must be the one the server bound the item to, and only a link she made names the client. Nil (and the item
    /// waits as unmatched, retried on every sync) when the link is not on this phone yet (another iPhone made it and
    /// the vault has not synced) or was cancelled.
    func link(for item: MailboxItem, payloadLinkID: String?) async -> FormLink? {
        guard let bound = item.formLinkId?.lowercased(), payloadLinkID?.lowercased() == bound,
              let id = UUID(uuidString: bound), let repository = vault.repository,
              let links = try? await repository.formLinks()
        else { return nil }
        return links.first { $0.id == id }
    }

    /// A health form sent through a form link: filed into the client the link was made for.
    func processLinkedIntake(_ payload: IntakePayload, item: MailboxItem) async {
        guard let link = await link(for: item, payloadLinkID: payload.linkId), link.target.isHealth else {
            return record(item, .unmatched)
        }
        if await importIntake(payload, item: item, clientID: link.clientID, link: link) { formLinkAnswered?() }
    }

    /// Her own form answered through its link: kept sealed with the client, against the version it was given on.
    /// An answer to a version this iPhone does not have waits as unmatched (the vault may not have synced it yet).
    func processFormAnswer(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? FormAnswersPayload.decode(plaintext) else { return record(item, .badPayload) }
        guard let repository = vault.repository else { return }
        guard let link = await link(for: item, payloadLinkID: payload.linkID.uuidString),
              link.target == .custom(formID: payload.formID, version: payload.version)
        else { return record(item, .unmatched) }
        do {
            if let forms, forms.version(payload.version, of: payload.formID) == nil { try? await forms.load() }
            guard let form = forms?.version(payload.version, of: payload.formID) else {
                return record(item, .unmatched)
            }
            let submittedAt = payload.submittedAt ?? item.createdAt
            let response = FormResponse(
                clientID: link.clientID, formID: payload.formID, version: payload.version,
                answers: FormResponseRules.kept(payload.answers, for: form), linkID: link.id,
                sourceItemID: item.id, localeID: payload.localeID, submittedAt: submittedAt, receivedAt: currentDate()
            )
            let imported = try await repository.importFormResponse(response)
            // Filed by an earlier try that stopped before it reached the link: the link gets the stored one.
            let earlier = imported ? nil : try await repository.formResponses(for: link.clientID)
                .first { $0.sourceItemID == item.id }
            try await answer(link, with: earlier?.id ?? response.id, at: submittedAt)
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            formLinkAnswered?()
            guard imported, ringsLocally(for: item.id) else { return }
            await notifier.post(MailboxNotification.formAnswer(
                itemID: item.id, clientID: link.clientID, responseID: response.id, prefs: prefs.load(),
                now: currentDate(), calendar: .current
            ))
        } catch {
            report(error)
        }
    }

    /// Records on the link that it brought its answer (once: a second answer never replaces the first).
    func answer(_ link: FormLink, with answerID: UUID, at date: Date) async throws {
        guard let repository = vault.repository else { return }
        let answered = FormLinkRules.answered(link, answerID: answerID, at: date)
        guard answered != link else { return }
        try await repository.save(answered)
    }
}
