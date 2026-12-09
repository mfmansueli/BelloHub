//
//  CustomForm.swift
//  BelloHub
//

import Foundation

/// One version of one of her own forms (Pro, D121): her title and words, her questions, and, when she wants a result,
/// her indicators and their ranges. Any topic, not only health (the health form is `HealthFormTemplate`, free).
///
/// Versions work like the health form's: once a version is **used** (a link was made for it, so a client may answer
/// it), its questions, values and ranges are never rewritten; changing them saves the next version, and every answer
/// keeps the version it was given on (`CustomFormRules.edited`). A version nobody used yet is edited in place. The
/// title and the description are hers to fix on any version.
///
/// Everything here is seen only by her. What the client sees is `PublicForm`: questions and answers, never values,
/// indicators, ranges or results.
struct CustomForm: Identifiable, Hashable, Codable, Sendable {
    /// The same for every version of the form.
    let formID: UUID
    let version: Int
    var title: String
    /// Her description, shown to the client above the questions.
    var details: String
    var questions: [CustomFormQuestion]
    /// "Result by points": her answers add values to the indicators and the result is the range they land in. Off
    /// keeps the indicators and values, so turning it on again restores them.
    var scoresPoints: Bool
    var indicators: [FormIndicator]
    /// The profession template it was copied from (`FormTemplateLibrary`), nil for a blank form.
    var templateKey: String?
    /// When the form itself was first made (version 1), so the library keeps its order across versions.
    let firstCreatedAt: Date
    /// When this version was made.
    let createdAt: Date
    var updatedAt: Date
    /// When this version was first used (the first link for it). Set once, never cleared: from then on the version is
    /// locked (`CustomFormRules.merged`).
    var usedAt: Date?
    /// When she archived the form (kept on its current version). An archived form is not offered for sending and
    /// leaves the list; nothing of it is deleted, and Restore brings it back.
    var archivedAt: Date?
    /// When she last archived it or brought it back, so a copy that does not know (another iPhone's, or one read
    /// before) never undoes it (`CustomFormRules.takingArchive`).
    var archiveChangedAt: Date?
    /// Questions, or a consent to sign by link (D188). Every form stored before D188 reads as questions.
    var kind: CustomFormKind
    /// Only for a consent: her words, their hash and the selfie choice. A consent has no questions.
    var consent: FormConsentText?

    /// Derived from the form and the version, so two phones that both save version 3 write the same record.
    var id: UUID { Self.id(formID: formID, version: version) }

    var isUsed: Bool { usedAt != nil }
    var isArchived: Bool { archivedAt != nil }

    init(
        formID: UUID = UUID(), version: Int = 1, title: String, details: String = "",
        questions: [CustomFormQuestion] = [], scoresPoints: Bool = false, indicators: [FormIndicator] = [],
        templateKey: String? = nil, firstCreatedAt: Date? = nil, createdAt: Date, updatedAt: Date? = nil,
        usedAt: Date? = nil, archivedAt: Date? = nil, archiveChangedAt: Date? = nil,
        kind: CustomFormKind = .questions, consent: FormConsentText? = nil
    ) {
        self.formID = formID
        self.version = version
        self.title = title
        self.details = details
        self.questions = questions
        self.scoresPoints = scoresPoints
        self.indicators = indicators
        self.templateKey = templateKey
        self.firstCreatedAt = firstCreatedAt ?? createdAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.usedAt = usedAt
        self.archivedAt = archivedAt
        self.archiveChangedAt = archiveChangedAt
        self.kind = kind
        self.consent = consent
    }

    private enum CodingKeys: String, CodingKey {
        case formID, version, title, details, questions, scoresPoints, indicators, templateKey, firstCreatedAt
        case createdAt, updatedAt, usedAt, archivedAt, archiveChangedAt, kind, consent
    }

    /// Reads every version stored before D188 too: no `kind` is a form of questions, no `consent` is none.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        formID = try container.decode(UUID.self, forKey: .formID)
        version = try container.decode(Int.self, forKey: .version)
        title = try container.decode(String.self, forKey: .title)
        details = try container.decode(String.self, forKey: .details)
        questions = try container.decode([CustomFormQuestion].self, forKey: .questions)
        scoresPoints = try container.decode(Bool.self, forKey: .scoresPoints)
        indicators = try container.decode([FormIndicator].self, forKey: .indicators)
        templateKey = try container.decodeIfPresent(String.self, forKey: .templateKey)
        firstCreatedAt = try container.decode(Date.self, forKey: .firstCreatedAt)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        usedAt = try container.decodeIfPresent(Date.self, forKey: .usedAt)
        archivedAt = try container.decodeIfPresent(Date.self, forKey: .archivedAt)
        archiveChangedAt = try container.decodeIfPresent(Date.self, forKey: .archiveChangedAt)
        kind = try container.decodeIfPresent(CustomFormKind.self, forKey: .kind) ?? .questions
        consent = try container.decodeIfPresent(FormConsentText.self, forKey: .consent)
    }

    /// A form of questions is stored exactly as before D188 (no `kind`, no `consent` key), so every copy of it, old
    /// app or new, reads the same record; only a consent carries the two.
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(formID, forKey: .formID)
        try container.encode(version, forKey: .version)
        try container.encode(title, forKey: .title)
        try container.encode(details, forKey: .details)
        try container.encode(questions, forKey: .questions)
        try container.encode(scoresPoints, forKey: .scoresPoints)
        try container.encode(indicators, forKey: .indicators)
        try container.encodeIfPresent(templateKey, forKey: .templateKey)
        try container.encode(firstCreatedAt, forKey: .firstCreatedAt)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encodeIfPresent(usedAt, forKey: .usedAt)
        try container.encodeIfPresent(archivedAt, forKey: .archivedAt)
        try container.encodeIfPresent(archiveChangedAt, forKey: .archiveChangedAt)
        if kind != .questions { try container.encode(kind, forKey: .kind) }
        try container.encodeIfPresent(consent, forKey: .consent)
    }

    /// The form's id with the version folded into its last four bytes: stable, and distinct per version.
    static func id(formID: UUID, version: Int) -> UUID {
        var bytes = formID.uuid
        let value = UInt32(clamping: max(version, 0))
        bytes.12 ^= UInt8(truncatingIfNeeded: value >> 24)
        bytes.13 ^= UInt8(truncatingIfNeeded: value >> 16)
        bytes.14 ^= UInt8(truncatingIfNeeded: value >> 8)
        bytes.15 ^= UInt8(truncatingIfNeeded: value)
        return UUID(uuid: bytes)
    }

    func question(_ questionID: UUID) -> CustomFormQuestion? {
        questions.first { $0.id == questionID }
    }

    func indicator(_ indicatorID: UUID) -> FormIndicator? {
        indicators.first { $0.id == indicatorID }
    }

    /// What a client's answers are read against: everything but the title and the description. Two versions with the
    /// same content score every answer the same way.
    var content: Content {
        Content(
            questions: questions, scoresPoints: scoresPoints, indicators: indicators, kind: kind,
            consentHash: consent?.hash
        )
    }

    /// For a consent the content is what the client signs (D228): its words, her image-use words and her document's
    /// pages, all in one hash. Changing any on a used version makes a new one; the selfie, initials and "ask again"
    /// choices are not signed, so they change the version in place.
    struct Content: Hashable, Sendable {
        let questions: [CustomFormQuestion]
        let scoresPoints: Bool
        let indicators: [FormIndicator]
        let kind: CustomFormKind
        let consentHash: String?
    }
}
