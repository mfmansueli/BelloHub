//
//  CustomFormRules+Versions.swift
//  BelloHub
//

import Foundation

// Versions of her own forms (D131, D228): when an edit changes the version in place, when it saves the next one, and
// how a repository merges two copies of one version.
extension CustomFormRules {
    // MARK: - Versions

    /// The version to store after an edit. The same content (questions, values, ranges) updates the current
    /// version, even a used one (a new title or description). Changed content on a **used** version saves the next
    /// version, unused and dated `now`; the old one stays for the answers given on it. An unused version is edited in
    /// place. Nothing changed returns `current`. A draft begun on an older version (`baseVersion`; another iPhone saved
    /// one meanwhile) never replaces what it has not seen: it is the next version.
    static func edited(
        _ current: CustomForm, to draft: CustomForm, basedOn baseVersion: Int? = nil, now: Date
    ) -> CustomForm {
        let cleanedDraft = cleaned(draft)
        let sameContent = cleanedDraft.content == current.content
        let sameWords = cleanedDraft.title == current.title && cleanedDraft.details == current.details
            && cleanedDraft.consent == current.consent
        if sameContent && sameWords { return current }
        if !isBehind(current, baseVersion), sameContent || !current.isUsed {
            var updated = current
            updated.title = cleanedDraft.title
            updated.details = cleanedDraft.details
            updated.questions = cleanedDraft.questions
            updated.scoresPoints = cleanedDraft.scoresPoints
            updated.indicators = cleanedDraft.indicators
            updated.kind = cleanedDraft.kind
            updated.consent = cleanedDraft.consent
            updated.updatedAt = now
            return updated
        }
        return CustomForm(
            formID: current.formID, version: current.version + 1, title: cleanedDraft.title,
            details: cleanedDraft.details, questions: cleanedDraft.questions, scoresPoints: cleanedDraft.scoresPoints,
            indicators: cleanedDraft.indicators, templateKey: current.templateKey,
            firstCreatedAt: current.firstCreatedAt, createdAt: now, archivedAt: current.archivedAt,
            archiveChangedAt: current.archiveChangedAt, kind: cleanedDraft.kind, consent: cleanedDraft.consent
        )
    }

    /// Whether the draft, as it would be saved, differs from `base` in its words or its content.
    static func differs(_ draft: CustomForm, from base: CustomForm) -> Bool {
        let lhs = cleaned(draft)
        let rhs = cleaned(base)
        return lhs.title != rhs.title || lhs.details != rhs.details || lhs.content != rhs.content
            || lhs.consent != rhs.consent
    }

    /// Whether this edit will save the next version (the builder says so before she saves).
    static func editCreatesVersion(
        _ current: CustomForm, to draft: CustomForm, basedOn baseVersion: Int? = nil
    ) -> Bool {
        if isBehind(current, baseVersion) { return differs(draft, from: current) }
        return current.isUsed && cleaned(draft).content != current.content
    }

    private static func isBehind(_ current: CustomForm, _ baseVersion: Int?) -> Bool {
        baseVersion.map { $0 < current.version } ?? false
    }

    /// The version a repository stores when `incoming` arrives over `existing` (the same form and version), or nil
    /// when it must refuse: a used version keeps its content for good. `usedAt` is never cleared, so an old copy
    /// saved from another phone cannot unlock it, and the archive state is the one that changed last. Both repository
    /// implementations ask this: one owner.
    static func merged(_ incoming: CustomForm, over existing: CustomForm?) -> CustomForm? {
        guard let existing else { return incoming }
        if existing.isUsed && existing.content != incoming.content { return nil }
        var merged = incoming
        merged.usedAt = [existing.usedAt, incoming.usedAt].compactMap(\.self).min()
        return takingArchive(of: existing, into: merged)
    }

    /// The version marked used (the first link for it was made). Already used keeps its first date.
    static func markingUsed(_ form: CustomForm, now: Date) -> CustomForm {
        guard form.usedAt == nil else { return form }
        var updated = form
        updated.usedAt = now
        return updated
    }

    /// The latest version of each form, in the order the forms were first made, archived as she last left the form:
    /// a version saved by an iPhone that did not know it was archived does not bring it back.
    static func currentVersions(of versions: [CustomForm]) -> [CustomForm] {
        Dictionary(grouping: versions, by: \.formID).values
            .compactMap { versions in
                let current = versions.max { $0.version < $1.version }
                return current.map { versions.reduce($0) { takingArchive(of: $1, into: $0) } }
            }
            .sorted { ($0.firstCreatedAt, $0.formID.uuidString) < ($1.firstCreatedAt, $1.formID.uuidString) }
    }

    /// One stored version, for reading an answer against the questions it was given on.
    static func version(_ version: Int, of formID: UUID, in versions: [CustomForm]) -> CustomForm? {
        versions.first { $0.formID == formID && $0.version == version }
    }
}
