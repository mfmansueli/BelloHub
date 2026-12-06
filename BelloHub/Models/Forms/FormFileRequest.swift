//
//  FormFileRequest.swift
//  BelloHub
//

import Foundation

/// What a file request asks the client for (D188, C2): how many files (1 to 3, `FormRequestRules.fileCounts`). "What
/// file" is the question's text. The page takes a PDF or a photo, up to `FormRequestRules.maxFileBytes` each.
/// Published inside `PublicForm`: the coding keys are part of the wire.
struct FormFileRequest: Hashable, Codable, Sendable {
    var count: Int

    init(count: Int = 1) {
        self.count = count
    }
}
