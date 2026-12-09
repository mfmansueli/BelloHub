//
//  ConsentDocumentRender.swift
//  BelloHub
//

import Foundation

/// A document she attached, drawn into pages (D227): what the consent keeps (`attachment`: the name and each page's
/// hash and size) and the pages' bytes, to keep in her vault (`ConsentPageRepository`).
struct ConsentDocumentRender: Sendable {
    let attachment: ConsentAttachment
    let images: [ConsentPageImage]
}
