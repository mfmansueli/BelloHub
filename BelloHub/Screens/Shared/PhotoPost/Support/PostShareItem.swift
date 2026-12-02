//
//  PostShareItem.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// One picture of the post for the share sheet, drawn when the place she chose asks for it. The bytes stay in memory:
/// no file is written, and the name says nothing about the client.
struct PostShareItem: Identifiable {
    let id: Int
    let render: @MainActor @Sendable (_ page: Int) async throws -> Data

    var fileName: String { "bello-hub-\(id + 1)" }

    /// What the share sheet is handed: a JPEG that exists only once it is asked for.
    func provider() -> NSItemProvider {
        let provider = NSItemProvider()
        provider.suggestedName = fileName
        provider.registerDataRepresentation(for: .jpeg) { [id, render] completion in
            Task { @MainActor in
                do {
                    completion(try await render(id), nil)
                } catch {
                    completion(nil, error)
                }
            }
            return nil
        }
        return provider
    }
}
