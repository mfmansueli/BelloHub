//
//  ScriptedRecordStructuring.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `-uiVoice scripted`: structuring that answers with a fixed draft after a short wait, so a UI test sees the
/// organizing screen and then the review. It fills only the fields it finds in `fields`, picked by the last part of
/// the key, and answers the first choice field with a word no list has (MR-C16, CV-DT6). A second dictation in the same
/// visit answers the technique differently, so the review shows before → now. `-uiVoice scriptedFails` fails, for
/// CV-DT5. DEBUG only; it never ships.
struct ScriptedRecordStructuring: RecordStructuring {
    /// How many times it was asked; an actor, so the struct stays `Sendable`.
    actor Calls {
        private var count = 0
        func next() -> Int {
            count += 1
            return count
        }
    }

    var delay: Duration = .milliseconds(700)
    var fails = false
    private let calls = Calls()

    func isAvailable(for locale: Locale) async -> Bool { true }

    func structure(
        transcript: String, fields: [StructuringField], locale: Locale
    ) async throws -> StructuredRecordDraft {
        try await Task.sleep(for: delay)
        if fails { throw ScriptedFailure.unavailable }
        let again = await calls.next() > 1
        let answers = [
            "notes": "Skin a little sensitive around the cheeks.",
            "technique": again ? "Extraction on the T-zone." : "Reduced intensity on the cheeks.",
            "products": "Calming serum",
            "result": "Responded well.",
            "nextSession": "Return in about 4 weeks."
        ]
        var values: [String: String] = [:]
        for field in fields {
            let suffix = field.key.split(separator: ".").last.map(String.init) ?? field.key
            if let answer = answers[suffix] { values[field.key] = answer }
        }
        if let choice = fields.first(where: { $0.kind == .choice || $0.kind == .multiChoice }) {
            values[choice.key] = "Neck"
        }
        return StructuredRecordDraft(values: values, summary: nil)
    }

    enum ScriptedFailure: Error {
        case unavailable
    }
}
#endif
