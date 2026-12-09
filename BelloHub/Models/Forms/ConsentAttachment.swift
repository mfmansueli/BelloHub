//
//  ConsentAttachment.swift
//  BelloHub
//

import Foundation

/// Her own document as a consent (D227, canvas F5b): a PDF or a picture she chose, drawn once into pages
/// (`ConsentPageRules`), shown to the client exactly as it is. The pages are part of what is signed, so another file
/// is new words: a sent consent then saves the next version (D228). The bytes live in the vault as `ConsentPageImage`;
/// this keeps only the file's name and the pages' hashes and sizes.
struct ConsentAttachment: Hashable, Codable, Sendable {
    /// The file's name as she chose it ("termo-peeling.pdf").
    var fileName: String
    var pages: [ConsentAttachmentPage]

    /// What the pages weigh together, for "3 pages · 240 KB".
    var byteCount: Int { pages.reduce(0) { $0 + $1.byteCount } }
}
