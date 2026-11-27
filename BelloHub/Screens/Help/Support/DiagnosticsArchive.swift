//
//  DiagnosticsArchive.swift
//  BelloHub
//

import CoreTransferable
import UniformTypeIdentifiers

/// The problem reports file as the share sheet hands it out (Mail attaches it, Files saves it), named
/// `DiagnosticsExport.fileName`. The bytes are built by `DiagnosticsExport` when Help draws the row.
struct DiagnosticsArchive: Transferable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .json) { $0.data }
            .suggestedFileName(DiagnosticsExport.fileName)
    }
}
