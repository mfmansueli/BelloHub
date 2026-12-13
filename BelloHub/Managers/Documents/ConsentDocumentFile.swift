//
//  ConsentDocumentFile.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// What the system's file importer gave back, read into memory.
struct ConsentDocumentFile: Equatable, Sendable {
    var fileName: String
    var contentType: UTType
    var data: Data
}
