//
//  FormReviewRules.swift
//  BelloHub
//

import Foundation

/// The rules of reviewing an answer to one of her forms (FORMS-C, D133), with no IO: which earlier answer it is
/// compared with, what finishing a review stores, and how a field update is kept on the answer. The review never asks
/// for Pro: reading her answers and results is never locked (D121).
enum FormReviewRules {
    /// The longest note kept; a longer one is cut (a note is a reminder, not a document).
    static let maxNoteLength = 2_000

    /// The answer to compare with: the newest earlier answer of the **same client** to the **same form** (any version)
    /// whose version is on this iPhone and shares at least one question with this one (`FormScoring.compare`).
    /// Nil when there is none: the review then shows no comparison.
    static func previousCompatible(
        of response: FormResponse, form: CustomForm, among responses: [FormResponse],
        version: (_ formID: UUID, _ version: Int) -> CustomForm?
    ) -> (response: FormResponse, form: CustomForm)? {
        comparable(with: response, form: form, among: responses, version: version).first
    }

    /// Every earlier answer she may compare this one with, the newest first ("Compare with").
    static func comparable(
        with response: FormResponse, form: CustomForm, among responses: [FormResponse],
        version: (_ formID: UUID, _ version: Int) -> CustomForm?
    ) -> [(response: FormResponse, form: CustomForm)] {
        earlier(of: response, among: responses).compactMap { candidate in
            guard let candidateForm = version(candidate.formID, candidate.version),
                  FormScoring.compare(
                      current: form, answers: response.answers, previous: candidateForm,
                      previousAnswers: candidate.answers
                  ) != nil else { return nil }
            return (candidate, candidateForm)
        }
    }

    /// The answer she sees after this one: the newest that waits for her, of any form and any client.
    static func next(after responseID: UUID, among waiting: [FormResponse]) -> FormResponse? {
        waiting.first { $0.id != responseID }
    }

    /// The client's answers to the same form before this one, the newest first.
    static func earlier(of response: FormResponse, among responses: [FormResponse]) -> [FormResponse] {
        responses.filter {
            $0.id != response.id && $0.clientID == response.clientID && $0.formID == response.formID
                && ($0.submittedAt, $0.id.uuidString) < (response.submittedAt, response.id.uuidString)
        }
        .sorted { ($0.submittedAt, $0.id.uuidString) > ($1.submittedAt, $1.id.uuidString) }
    }

    /// Whether an earlier answer was left out because the version it was given on is not on this iPhone: one newer
    /// than `compared`, or any of them when nothing is compared. The screen says it, so an older answer (or none) is
    /// never taken for the last one.
    static func skipsMissingVersion(
        of response: FormResponse, compared: FormResponse?, among responses: [FormResponse],
        version: (_ formID: UUID, _ version: Int) -> CustomForm?
    ) -> Bool {
        earlier(of: response, among: responses)
            .prefix { $0.id != compared?.id }
            .contains { version($0.formID, $0.version) == nil }
    }

    /// The answer once she finishes (or later edits) the review: her note (trimmed; empty is none) and decision.
    /// The first review sets `reviewedAt`, which takes it out of "Para ver"; saving the note again keeps that date.
    static func reviewed(
        _ response: FormResponse, note: String, decision: FormReviewDecision, now: Date, office: [FormAnswer]? = nil
    ) -> FormResponse {
        var reviewed = response
        let trimmed = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNoteLength))
        reviewed.note = trimmed.isEmpty ? nil : trimmed
        reviewed.decision = decision
        reviewed.reviewedAt = response.reviewedAt ?? now
        if let office { reviewed.officeAnswers = office.isEmpty ? nil : office }
        return reviewed
    }

    /// Opening an answer is reviewing it (P6, D231, F16): the first opening sets `reviewedAt`, which takes it out
    /// of "To review" everywhere and clears its Alert; her note, decision and her block stay as they are. An answer
    /// already reviewed is returned unchanged.
    static func opened(_ response: FormResponse, now: Date) -> FormResponse {
        guard response.isNew else { return response }
        var opened = response
        opened.reviewedAt = now
        return opened
    }

    /// The answer with a field update recorded: the decision becomes "update a field" and the update joins the
    /// trail (a second update of the same field keeps both, oldest first).
    static func recording(_ update: FormFieldUpdate, on response: FormResponse) -> FormResponse {
        var updated = response
        updated.fieldUpdates = (response.fieldUpdates ?? []) + [update]
        updated.decision = .updateField
        return updated
    }

    /// A field update, or nil when the new value says the same as the old one (nothing would change).
    static func update(
        before: RecordFieldEntry?, after: RecordFieldEntry, now: Date, operationID: UUID? = nil
    ) -> FormFieldUpdate? {
        let new = after.value.trimmingCharacters(in: .whitespacesAndNewlines)
        let old = before?.value.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !new.isEmpty, new != old else { return nil }
        var kept = after
        kept.value = new
        return FormFieldUpdate(before: old.isEmpty ? nil : before, after: kept, at: now, operationID: operationID)
    }

    /// Whether the record still says what she saw before confirming the update (spaces around it aside).
    static func isCurrent(_ update: FormFieldUpdate, stored: RecordFieldEntry?) -> Bool {
        trimmed(stored?.value) == trimmed(update.before?.value)
    }

    /// What is stored when `edited` (read as `base`) is written over `stored`, so an answer loaded earlier never
    /// overwrites a newer review: a review once finished stays finished, updates of the record join the trail, and a
    /// note or decision changes only when she changed it here. Two different notes written in two places are both kept.
    /// The answers are always the stored ones.
    static func merged(_ edited: FormResponse, basedOn base: FormResponse, over stored: FormResponse) -> FormResponse {
        var merged = stored
        merged.reviewedAt = [stored.reviewedAt, edited.reviewedAt].compactMap(\.self).min()
        merged.note = mergedNote(edited: edited.note, base: base.note, stored: stored.note)
        merged.decision = edited.decision == base.decision ? stored.decision : edited.decision
        let added = (edited.fieldUpdates ?? []).filter { !hasApplied($0, on: stored) }
        if !added.isEmpty { merged.fieldUpdates = (stored.fieldUpdates ?? []) + added }
        merged.officeAnswers = mergedOffice(edited: edited.officeAnswers, base: base.officeAnswers,
                                            stored: stored.officeAnswers)
        return merged
    }

    /// Her block, question by question: what she changed here (against what she opened) is written over what is
    /// stored, and the rest stays as stored, so filling two different lines in two places keeps both.
    private static func mergedOffice(
        edited: [FormAnswer]?, base: [FormAnswer]?, stored: [FormAnswer]?
    ) -> [FormAnswer]? {
        let before = Dictionary((base ?? []).map { ($0.questionID, $0) }, uniquingKeysWith: { first, _ in first })
        let after = Dictionary((edited ?? []).map { ($0.questionID, $0) }, uniquingKeysWith: { first, _ in first })
        var result = stored ?? []
        // In her order (what she has now, then what she cleared), so the stored lines follow the form.
        var seen: Set<UUID> = []
        let ids = ((edited ?? []) + (base ?? [])).map(\.questionID).filter { seen.insert($0).inserted }
        for id in ids where before[id] != after[id] {
            result.removeAll { $0.questionID == id }
            if let changed = after[id] { result.append(changed) }
        }
        return result.isEmpty ? nil : result
    }

    static func isSame(_ first: FormFieldUpdate, _ second: FormFieldUpdate) -> Bool {
        if let id = first.operationID, let other = second.operationID { return id == other }
        return first == second
    }

    /// Whether this very update is already in the answer's trail.
    static func hasApplied(_ update: FormFieldUpdate, on response: FormResponse) -> Bool {
        (response.fieldUpdates ?? []).contains { isSame($0, update) }
    }

    private static func mergedNote(edited: String?, base: String?, stored: String?) -> String? {
        if edited == base || edited == stored { return stored }
        if stored == base { return edited }
        guard let edited, let stored else { return stored ?? edited }
        return "\(stored)\n\n\(edited)"
    }

    private static func trimmed(_ value: String?) -> String {
        value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}
