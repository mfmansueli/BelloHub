//
//  SharedDocument.swift
//  BelloHub
//

import CoreTransferable
import UniformTypeIdentifiers

/// A kept document handed to the share sheet ("Open", #8) from memory, in the type it was stored with, so it opens
/// in Files, Preview or Print without the app writing it to disk.
struct SharedDocument: Transferable {
    let document: ConsentDocument

    private var type: UTType { UTType(document.contentType) ?? .data }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .pdf) { $0.document.data }
            .exportingCondition { $0.type.conforms(to: .pdf) }
        DataRepresentation(exportedContentType: .image) { $0.document.data }
            .exportingCondition { $0.type.conforms(to: .image) }
        DataRepresentation(exportedContentType: .data) { $0.document.data }
            .suggestedFileName { $0.document.fileName ?? "" }
    }
}
