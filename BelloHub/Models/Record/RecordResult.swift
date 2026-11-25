//
//  RecordResult.swift
//  BelloHub
//

enum RecordResult: String, PersistedEnum {
    case great
    case good
    case neutral
    case reaction
    /// She chose no result (CLI-05 / WORK-26): never stored as "neutral", which she did not pick. Records saved before
    /// this case existed with no choice read as neutral; they cannot be told apart.
    case notRecorded

    static let fallback = RecordResult.neutral

    /// The results she can pick on the form, in order. "Not recorded" is what no pick means, never a chip.
    static let choices: [RecordResult] = [.great, .good, .neutral, .reaction]
}
