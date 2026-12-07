//
//  IntakePayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of an `intake` envelope (docs/06-PRIVACY-SECURITY.md section 3.4), schema 2 (D55) or the older
/// schema 1 (a browser may have sealed one before the change: it still opens; its consent block and signature are
/// ignored, consents are the professional's own business). Answers are typed by the browser: a boolean is yes/no, a
/// string is text, a list is choices.
struct IntakePayload: Equatable, Sendable {
    let schema: Int
    /// Empty when the form came through an individual form link (D132): `linkId` names it then.
    let bookingId: String
    let linkId: String?
    let localeId: String?
    /// The template version the client answered; nil when the page sent something that is not a number.
    let formVersion: Int?
    let answers: [String: HealthAnswer]
    /// What the client wrote under a yes whose question asks for details (12.2, D198), by question key. Empty when the
    /// page sent none; a detail without a yes beside it is dropped.
    var details: [String: String] = [:]
    let isForMinor: Bool
    let minorName: String?
    /// Schema 1 only.
    let clientName: String?
    let submittedAt: Date?

    /// Reads schema 1 and 2. Throws `DecodingError` when the JSON is not an intake payload.
    static func decode(_ data: Data) throws -> IntakePayload {
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "not an object"))
        }
        guard let schema = object["schema"] as? Int, (1...2).contains(schema),
              let bookingId = object["bookingId"] as? String,
              let rawAnswers = object["answers"] as? [String: Any]
        else { throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "not an intake payload")) }
        let linkId = (object["linkId"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        // A visit's form names its booking, a form link's names its link: one of the two, never neither.
        guard !bookingId.isEmpty || linkId != nil else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "no booking and no link"))
        }
        var answers: [String: HealthAnswer] = [:]
        for (key, value) in rawAnswers {
            guard let answer = HealthAnswer(payloadValue: value) else {
                throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "answer \(key)"))
            }
            answers[key] = answer
        }
        let details = Self.details(object["details"], answers: answers)
        let version = object["formVersion"]
        let formVersion = (version as? Int)
            ?? (version as? String).flatMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        return IntakePayload(
            schema: schema,
            bookingId: bookingId,
            linkId: linkId,
            localeId: object["localeId"] as? String,
            formVersion: formVersion,
            answers: answers,
            details: details,
            isForMinor: object["isForMinor"] as? Bool ?? false,
            minorName: (object["minorName"] as? String).flatMap { $0.isEmpty ? nil : $0 },
            clientName: (object["clientName"] as? String).flatMap { $0.isEmpty ? nil : $0 },
            submittedAt: (object["submittedAt"] as? String).flatMap(PayloadInstant.parse)
        )
    }

    /// The details of the yes answers: text only, trimmed, and only beside a yes. Anything else in the field is left
    /// out rather than failing the whole form (an older or newer page may send another shape).
    static func details(_ raw: Any?, answers: [String: HealthAnswer]) -> [String: String] {
        guard let raw = raw as? [String: Any] else { return [:] }
        var details: [String: String] = [:]
        for (key, value) in raw where answers[key] == .yes {
            guard let text = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty
            else { continue }
            details[key] = text
        }
        return details
    }
}

extension HealthAnswer {
    /// The browser's answer types (`boolean | string | string[]`), nothing else.
    init?(payloadValue: Any) {
        if let flag = payloadValue as? Bool {
            self = flag ? .yes : .no
        } else if let text = payloadValue as? String {
            self = .text(text)
        } else if let list = payloadValue as? [Any] {
            let strings = list.compactMap { $0 as? String }
            guard strings.count == list.count else { return nil }
            self = .choices(strings)
        } else {
            return nil
        }
    }
}
