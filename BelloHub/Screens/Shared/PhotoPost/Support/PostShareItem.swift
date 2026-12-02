//
//  PostShareItem.swift
//  BelloHub
//

import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// One picture of the post for the share sheet, drawn when the place she chose asks for it. The bytes stay in memory:
/// no file is written, and the name says nothing about the client.
struct PostShareItem: Transferable, Identifiable {
    let id: Int
    let render: @MainActor @Sendable (_ page: Int) async throws -> Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { item in
            try await item.render(item.id)
        }
    }

    /// What the share sheet is handed: a JPEG that exists only once it is asked for.
    func provider() -> NSItemProvider {
        let provider = NSItemProvider()
        provider.register(self)
        provider.suggestedName = "bello-hub-\(id + 1)"
        return provider
    }
}
