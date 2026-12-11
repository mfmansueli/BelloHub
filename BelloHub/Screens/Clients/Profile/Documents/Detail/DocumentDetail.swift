//
//  DocumentDetail.swift
//  BelloHub
//

import Foundation

/// A kept paper, file or patch test opened from Documents (#7, #8, A23f, D305): it reads first, in its own sheet,
/// and "Edit" in the corner opens its editor. A consent signed here or by link opens its signed copy instead (CV-DO7).
enum DocumentDetail: Identifiable, Hashable, Sendable {
    case paper(ConsentRecord)
    case file(ClientFile)
    case patchTest(PatchTest)

    var id: String {
        switch self {
        case .paper(let record): "paper.\(record.id.uuidString)"
        case .file(let file): "file.\(file.id.uuidString)"
        case .patchTest(let test): "patchTest.\(test.id.uuidString)"
        }
    }

    /// The document it keeps, shown and opened from the sheet.
    var document: ConsentDocument? {
        switch self {
        case .paper(let record): record.document
        case .file(let file): file.document
        case .patchTest: nil
        }
    }
}
