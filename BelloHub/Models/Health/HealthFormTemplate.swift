//
//  HealthFormTemplate.swift
//  BelloHub
//

import Foundation

/// One version of the health form the professional asks: which questions are on, and how often she asks again.
/// Versions are never rewritten. Editing the questions creates the next version, so a form signed on version 2 can
/// always be read against the questions version 2 asked (`HealthForm.formVersion`), and a signed form is never
/// touched (docs/05-DATA-MODEL.md). Stored in the clear: which questions she asks is not clinical.
struct HealthFormTemplate: Identifiable, Hashable, Codable, Sendable {
    let version: Int
    /// Every question it asks, in the order the client reads them: the catalog's keys and hers (`own.`), mixed as she
    /// put them (D364). A key this version of the app does not know is kept in its place, so editing on an old build
    /// never drops a question a newer build turned on. Read the order through `allQuestionKeys`.
    var questionKeys: [String]
    /// "Ask again every": a client is asked to review her answers this many months after she signed.
    var reviewEveryMonths: Int
    /// The questions she wrote herself (12.2): their words, while `questionKeys` says where each is asked. Empty in
    /// every version stored before them, and then not written at all, so a template without them keeps its stored
    /// shape.
    var ownQuestions: [HealthOwnQuestion]
    let createdAt: Date
    var updatedAt: Date

    /// Derived from the version, so two phones that both create version 3 write the same record instead of two.
    var id: UUID { Self.id(forVersion: version) }

    init(
        version: Int, questionKeys: [String], reviewEveryMonths: Int, createdAt: Date, updatedAt: Date? = nil,
        ownQuestions: [HealthOwnQuestion] = []
    ) {
        self.version = version
        self.questionKeys = questionKeys
        self.reviewEveryMonths = reviewEveryMonths
        self.ownQuestions = ownQuestions
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
    }

    private enum CodingKeys: String, CodingKey {
        case version, questionKeys, reviewEveryMonths, createdAt, updatedAt, ownQuestions
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decode(Int.self, forKey: .version)
        questionKeys = try container.decode([String].self, forKey: .questionKeys)
        reviewEveryMonths = try container.decode(Int.self, forKey: .reviewEveryMonths)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        ownQuestions = try container.decodeIfPresent([HealthOwnQuestion].self, forKey: .ownQuestions) ?? []
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(version, forKey: .version)
        try container.encode(questionKeys, forKey: .questionKeys)
        try container.encode(reviewEveryMonths, forKey: .reviewEveryMonths)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        if !ownQuestions.isEmpty { try container.encode(ownQuestions, forKey: .ownQuestions) }
    }

    static func id(forVersion version: Int) -> UUID {
        let digits = String(format: "%012d", max(version, 0))
        return UUID(uuidString: "B3110000-0000-4000-8002-\(digits)") ?? UUID()
    }

    func asks(_ questionKey: String) -> Bool {
        questionKeys.contains(questionKey) || ownQuestions.contains { $0.key == questionKey }
    }

    /// Every question it asks, in the client's order: `questionKeys` as she put them, then any question of hers the
    /// list does not place (a version stored before D364 listed only the catalog's). An `own.` key with no question
    /// of hers behind it is left out: there are no words to ask.
    var allQuestionKeys: [String] {
        let own = Set(ownQuestions.map(\.key))
        let placed = questionKeys.filter { !HealthOwnQuestion.isOwnKey($0) || own.contains($0) }
        return placed + ownQuestions.map(\.key).filter { !placed.contains($0) }
    }
}
