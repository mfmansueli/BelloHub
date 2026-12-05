//
//  ProfessionFileSuggestion.swift
//  BelloHub
//

/// A file her profession often asks for or receives (`fileSuggestions` in the profession catalog): a chip in a file
/// request and in "What is it" when she keeps a file the client brought. "Medical clearance" for estheticians and
/// massage therapists, "Recent exams" for injectors and foot care. The app never reads the file.
struct ProfessionFileSuggestion: Identifiable, Hashable, Codable, Sendable {
    /// The same in every language.
    let key: String
    /// "Medical clearance".
    let title: String
    /// The line the client reads under it in a request.
    let details: String

    var id: String { key }
}
