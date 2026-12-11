//
//  ClientFormRules.swift
//  BelloHub
//

import Foundation

/// The rules of the new-client and edit-client forms with no UI: what is wrong with a draft, how a draft becomes a
/// `Client`, and whether a draft changed. One owner (CLAUDE.md section 2): the screens and the ViewModel only ask here.
///
/// A name is required. A new client needs a phone, typed twice (D62-2); an edit may clear it, in both fields. The phone
/// has to be a real number of the country beside it, which starts as the **business region**, and is kept in
/// international form. Its one problem is shown next to its field: first a bad number, then a confirmation that is
/// another number. A stored number she does not touch is never read again (`PhoneFieldEditor`). The e-mail is optional
/// (D62-2, CLI-02): only an e-mail she typed has to be confirmed, and it is only checked lightly, so a strict check
/// never turns a harmless typo into a blocked save.
struct ClientFormRules: Sendable {
    enum Issue: Hashable, Sendable {
        case nameMissing
        case phoneMissing
        case phone(PhoneFailureReason)
        case phoneMismatch
        case emailInvalid
        case emailMismatch
        case birthday(BirthdayInput.Problem)
    }

    /// The rules of the two phone fields, which draw with the same ones. A new field starts in the business region.
    let editor: PhoneFieldEditor

    /// `regionCode` is the business region (`ProfessionalProfile.regionCode`). Without a known one the field starts
    /// with no country and asks for it: guessing one would save a number nobody can call.
    init(phones: any PhoneParsing, regionCode: String?) {
        editor = PhoneFieldEditor(phones: phones, suggestedCountry: regionCode?.uppercased())
    }

    // MARK: - Validation

    /// Everything wrong with `draft`, in the order of the fields. `original` is the client being edited.
    func issues(in draft: ClientFormDraft, original: Client? = nil, now: Date, calendar: Calendar) -> [Issue] {
        let draft = draft.trimmed
        var found: [Issue] = []
        if draft.name.isEmpty { found.append(.nameMissing) }

        if draft.phone.isEmpty {
            if original == nil {
                found.append(.phoneMissing)
            } else if !draft.confirmPhone.isEmpty {
                // One field cleared can be a slip: the number is only removed when both are empty.
                found.append(.phoneMismatch)
            }
        } else {
            // One problem at a time: a number that cannot be read has nothing to compare.
            if let failure = phoneIssue(in: draft) {
                found.append(.phone(failure))
            } else if draft.confirmPhone.isEmpty || !editor.isConfirmed(draft.phone, by: draft.confirmPhone) {
                found.append(.phoneMismatch)
            }
        }

        if !draft.email.isEmpty {
            if !Self.isPlausibleEmail(draft.email) { found.append(.emailInvalid) }
            if draft.confirmEmail.isEmpty || draft.email.lowercased() != draft.confirmEmail.lowercased() {
                found.append(.emailMismatch)
            }
        }

        if case .failure(let problem) = draft.birthday.resolve(currentYear: calendar.component(.year, from: now)) {
            found.append(.birthday(problem))
        }
        return found
    }

    func phoneIssue(in draft: ClientFormDraft) -> PhoneFailureReason? {
        if case .failure(let reason) = editor.number(in: draft.phone) { reason } else { nil }
    }

    /// The stored form of the number in `draft`; nil while there is none.
    func phone(in draft: ClientFormDraft) -> String? {
        try? editor.number(in: draft.phone).get()
    }

    /// A light check: one `@`, something before it, and a dot inside the domain with letters on both sides.
    static func isPlausibleEmail(_ text: String) -> Bool {
        guard !text.contains(where: \.isWhitespace) else { return false }
        let parts = text.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        let domain = parts[1]
        guard let dot = domain.lastIndex(of: "."), dot != domain.startIndex,
              domain.index(after: dot) != domain.endIndex else { return false }
        return true
    }

    // MARK: - Draft to client

    /// A new client from `draft`, or nil while there are issues. She is `manual` (typed in by the professional).
    func newClient(
        from draft: ClientFormDraft, id: UUID, now: Date, calendar: Calendar, source: ClientSource = .manual
    ) -> Client? {
        guard issues(in: draft, now: now, calendar: calendar).isEmpty else { return nil }
        let draft = draft.trimmed
        guard case .success(let phone) = editor.number(in: draft.phone),
              case .success(let birthday) = draft.birthday.resolve(currentYear: calendar.component(.year, from: now))
        else { return nil }
        return Client(
            id: id, name: draft.name, phoneE164: phone, email: draft.email.isEmpty ? nil : draft.email,
            tagIDs: draft.tagIDs, source: source, birthday: birthday, createdAt: now,
            importantNote: draft.importantNote.isEmpty ? nil : draft.importantNote, allergies: draft.allergies,
            fieldEntries: draft.fieldEntries.isEmpty ? nil : draft.fieldEntries
        )
    }

    /// `client` with the fields the edit form shows replaced by `draft`, or nil while there are issues. Everything the
    /// form does not show (her private notes, her lists, her source, her archive state) is left exactly as it was.
    func updated(_ client: Client, from draft: ClientFormDraft, now: Date, calendar: Calendar) -> Client? {
        guard issues(in: draft, original: client, now: now, calendar: calendar).isEmpty else { return nil }
        let draft = draft.trimmed
        guard case .success(let phone) = editor.number(in: draft.phone),
              case .success(let birthday) = draft.birthday.resolve(currentYear: calendar.component(.year, from: now))
        else { return nil }
        var result = client
        result.name = draft.name
        result.phoneE164 = phone
        result.email = draft.email.isEmpty ? nil : draft.email
        result.tagIDs = draft.tagIDs
        result.birthday = birthday
        result.onlineBookingStopped = draft.onlineBookingStopped
        result.stopReason = draft.onlineBookingStopped && !draft.stopReason.isEmpty ? draft.stopReason : nil
        result.remindersEnabled = draft.remindersEnabled
        return result
    }

    /// The draft a new client starts from: empty, in the business region.
    func newDraft() -> ClientFormDraft {
        let phone = editor.empty()
        return ClientFormDraft(phone: phone, confirmPhone: phone)
    }

    /// The draft the edit form starts from, with the stored number in both phone fields.
    func draft(for client: Client) -> ClientFormDraft {
        let phone = client.phoneE164.map(editor.showing) ?? editor.empty()
        let email = client.email ?? ""
        return ClientFormDraft(
            name: client.name, phone: phone, confirmPhone: phone, email: email, confirmEmail: email,
            tagIDs: client.tagIDs, importantNote: client.importantNote ?? "", birthday: BirthdayInput(client.birthday),
            onlineBookingStopped: client.onlineBookingStopped, stopReason: client.stopReason ?? "",
            remindersEnabled: client.remindersEnabled
        )
    }

    /// `draft` with another value in the phone field: the confirmation follows its country.
    func setting(phone: PhoneFieldValue, in draft: ClientFormDraft) -> ClientFormDraft {
        var draft = draft
        draft.phone = phone
        draft.confirmPhone = editor.following(phone, in: draft.confirmPhone)
        return draft
    }

    /// `draft` with the phones read again after the engine could not be loaded while she typed them.
    func refreshed(_ draft: ClientFormDraft) -> ClientFormDraft {
        var draft = draft
        draft.phone = editor.refreshed(draft.phone)
        draft.confirmPhone = editor.refreshed(draft.confirmPhone, confirming: draft.phone)
        return draft
    }

    // MARK: - Tags

    /// The color tokens a tag can have (`Tag.colorToken`), in the order a new tag takes them.
    static let tagColorTokens = ["rose", "sage", "peach", "sand"]

    /// A tag made on the spot takes the next color in turn, so the chips on a client do not all look the same.
    static func tagColorToken(forPosition position: Int) -> String {
        tagColorTokens[max(position, 0) % tagColorTokens.count]
    }

    // MARK: - Changes

    /// Whether `draft` differs from where the form started: what unsaved changes are, for the "discard?" question.
    /// Spaces around a text, the order of the tags and another way to write the same number do not count; a stop reason
    /// only counts while booking is stopped.
    func isDirty(_ draft: ClientFormDraft, comparedTo initial: ClientFormDraft) -> Bool {
        Self.normalized(draft) != Self.normalized(initial)
            || !editor.isSame(draft.phone, initial.phone) || !editor.isSame(draft.confirmPhone, initial.confirmPhone)
    }

    private static func normalized(_ draft: ClientFormDraft) -> ClientFormDraft {
        var result = draft.trimmed
        // Compared as numbers, not as text.
        result.phone = PhoneFieldValue()
        result.confirmPhone = PhoneFieldValue()
        result.tagIDs = result.tagIDs.sorted { $0.uuidString < $1.uuidString }
        if !result.onlineBookingStopped { result.stopReason = "" }
        return result
    }
}
