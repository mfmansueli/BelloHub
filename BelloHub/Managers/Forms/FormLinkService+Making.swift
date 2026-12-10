//
//  FormLinkService+Making.swift
//  BelloHub
//

import Foundation

/// What making a link takes: what is asked, the attempt kept before the server hears of it, and the version's lock.
extension FormLinkService {
    struct Draft {
        let target: FormLinkTarget
        let title: String
        let details: String?
        let questionCount: Int
        /// What her own form asks, as it goes to the server; nil for the health form.
        var content: CustomForm.Content?
        /// When her own form was last changed.
        var changedAt: Date?
        /// A consent (D188 G), kept on the link.
        var kind: CustomFormKind?
    }

    func prepare(
        _ target: FormLinkTarget, repository: any ClientRecordRepository
    ) async throws(FormLinkError) -> Draft {
        switch target {
        case .health:
            // The page serves her published health form; the link records the version she has now.
            let templates = (try? await repository.healthFormTemplates()) ?? []
            guard let current = HealthFormTemplateRules.current(of: templates) else { throw .noHealthForm }
            return Draft(
                target: .health(version: current.version), title: "", details: nil,
                questionCount: current.allQuestionKeys.count
            )
        case .custom(let formID, let version):
            guard let forms else { throw .formUnavailable }
            guard !FormLinkRules.needsPro(target, access: forms.currentAccess) else { throw .needsPro }
            do {
                // As it is now: her other iPhone may have corrected it since it was read here.
                try await forms.load()
            } catch {
                throw .vaultUnavailable
            }
            // A form of questions needs a question; a consent (D188 G) needs its words.
            guard let stored = forms.version(version, of: formID), FormLinkRules.canPublish(stored) else {
                throw .formUnavailable
            }
            // What the server would refuse is said here, with what to change, instead of a refusal that reads like
            // a network failure (the owner's 114-question import, 2026-12-07).
            guard CustomFormRules.saveIssues(stored).isEmpty else { throw .needsChanges }
            return Draft(
                target: target, title: stored.title, details: stored.details, questionCount: stored.questions.count,
                content: stored.content, changedAt: stored.updatedAt,
                kind: stored.kind == .consent ? .consent : nil
            )
        }
    }

    /// The server has the link: from here the version's questions are never rewritten. Changed on her other iPhone in
    /// between, the link is let go (nobody has its address) and she tries again with the form as it is now.
    func lockVersion(
        of attempt: FormLink, as draft: Draft, repository: any ClientRecordRepository
    ) async throws(FormLinkError) {
        guard case .custom(let formID, let version) = draft.target else { return }
        guard let forms else { throw .formUnavailable }
        let locked: CustomForm
        do {
            locked = try await forms.markUsed(formID: formID, version: version)
        } catch {
            // The attempt stays unconfirmed: trying again finishes it, with the same id.
            throw .vaultUnavailable
        }
        guard locked.content != draft.content else { return }
        await drop(attempt, repository: repository)
        throw .formUnavailable
    }

    enum Attempt {
        /// Already made and still open.
        case open(FormLink)
        /// Asked for, or about to be, and not confirmed yet.
        case unconfirmed(FormLink)
    }

    /// What this creation continues, read from the vault (a lock empties the list in memory, and her other iPhone may
    /// have made the link): the open link, the unconfirmed one for the same client and version, or a new one kept
    /// before the server is asked, so a timeout, a retry or a relaunch always uses the same id.
    func startAttempt(
        _ draft: Draft, clientID: UUID, visit: FormLinkVisit?, repository: any ClientRecordRepository
    ) async throws(FormLinkError) -> Attempt {
        do {
            let stored = try await repository.formLinks()
            let made = stored.filter { !$0.isPending }
            if let open = FormLinkRules.openLink(for: clientID, target: draft.target, among: made, now: now()) {
                return .open(open)
            }
            if let kept = FormLinkRules.pendingLink(
                for: clientID, target: draft.target, among: stored, now: now()
            ) {
                // A form edited since the first try asks something else, which the server refuses under the same id.
                if let changed = draft.changedAt, let since = kept.pendingSince, changed > since {
                    await drop(kept, repository: repository)
                } else {
                    return .unconfirmed(kept)
                }
            }
            let attempt = FormLink(
                clientID: clientID, target: draft.target, title: draft.title, questionCount: draft.questionCount,
                createdAt: now(), expiresAt: FormLinkRules.expiry(createdAt: now()), publishedDetails: draft.details,
                pendingSince: now(), visit: visit, formKind: draft.kind
            )
            try await repository.save(attempt)
            unconfirmed.append(attempt)
            return .unconfirmed(attempt)
        } catch {
            throw .vaultUnavailable
        }
    }

    /// What the link's page asks, as it was published: the words of a version can be corrected later, the link keeps
    /// the ones it was made with. A consent publishes its words exactly as that version keeps them (D188 G2).
    func publishedContent(of link: FormLink) throws(FormLinkError) -> FormLinkContent {
        guard case .custom(let formID, let version) = link.target else { return .health }
        guard var form = forms?.version(version, of: formID) else { throw .formUnavailable }
        form.title = link.title
        form.details = link.publishedDetails ?? form.details
        if form.kind == .consent {
            guard let consent = PublicConsent(form) else { throw .formUnavailable }
            return .consent(consent)
        }
        return .form(PublicForm(form))
    }

    /// W9 (D253 option 3): the client gave a health form before (by link, on the booking page, here or on paper), so
    /// her link asks what changed. A vault that cannot be read asks as for a new client: nothing is lost.
    private func hasGivenHealthForm(clientID: UUID) async -> Bool {
        guard let repository = vault.repository else { return false }
        let forms = (try? await repository.healthForms(for: clientID)) ?? []
        let records = (try? await repository.consents(for: clientID)) ?? []
        return HealthFormTemplateRules.lastHealthFormDate(forms: forms, records: records) != nil
    }

    func publish(_ link: FormLink, content: FormLinkContent) async throws(FormLinkError) -> FormLinkAddress {
        try await sendPages(of: content)
        let asksWhatChanged = content == .health ? await hasGivenHealthForm(clientID: link.clientID) : false
        do {
            return try await inbox.createFormLink(
                linkId: link.wireID, content: content, visit: link.visit,
                asksWhatChanged: asksWhatChanged
            )
        } catch {
            throw .server((error as? BookingRepositoryError) ?? .rejected)
        }
    }
}
