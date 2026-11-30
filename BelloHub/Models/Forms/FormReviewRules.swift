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
        let earlier = responses.filter {
            $0.id != response.id && $0.clientID == response.clientID && $0.formID == response.formID
                && ($0.submittedAt, $0.id.uuidString) < (response.submittedAt, response.id.uuidString)
        }
        .sorted { ($0.submittedAt, $0.id.uuidString) > ($1.submittedAt, $1.id.uuidString) }
        for candidate in earlier {
            guard let candidateForm = version(candidate.formID, candidate.version),
                  FormScoring.compare(
                      current: form, answers: response.answers, previous: candidateForm,
                      previousAnswers: candidate.answers
                  ) != nil else { continue }
            return (candidate, candidateForm)
        }
        return nil
    }

    /// The answer once she finishes (or later edits) the review: her note (trimmed; empty is none) and decision.
    /// The first review sets `reviewedAt`, which takes it out of "Para ver"; saving the note again keeps that date.
    static func reviewed(
        _ response: FormResponse, note: String, decision: FormReviewDecision, now: Date
    ) -> FormResponse {
        var reviewed = response
        let trimmed = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNoteLength))
        reviewed.note = trimmed.isEmpty ? nil : trimmed
        reviewed.decision = decision
        reviewed.reviewedAt = response.reviewedAt ?? now
        return reviewed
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
        before: RecordFieldEntry?, after: RecordFieldEntry, now: Date
    ) -> FormFieldUpdate? {
        let new = after.value.trimmingCharacters(in: .whitespacesAndNewlines)
        let old = before?.value.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !new.isEmpty, new != old else { return nil }
        var kept = after
        kept.value = new
        return FormFieldUpdate(before: old.isEmpty ? nil : before, after: kept, at: now)
    }
}
