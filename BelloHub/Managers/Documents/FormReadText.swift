//
//  FormReadText.swift
//  BelloHub
//

/// The text read from her form, line by line in reading order, and how many pages it had.
struct FormReadText: Equatable, Sendable {
    var lines: [String]
    var pageCount: Int
    /// The file's name ("Anamnesis form.pdf"), or nil for a scan or a photo.
    var fileName: String?
}
