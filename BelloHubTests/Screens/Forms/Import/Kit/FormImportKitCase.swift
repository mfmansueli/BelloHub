//
//  FormImportKitCase.swift
//  BelloHubTests
//

import Foundation

/// One case of the owner's import test kit (BelloHubTests/Resources/FormImport/Kit, `kit-gabarito.json`, written by
/// hand against the documents, in pt-BR): the fields the document asks for, in order, with what the editor can publish
/// of each, and for the consent its paragraphs in order. Decoded as the kit writes it; nothing here is read by the app.
struct FormImportKitCase: Decodable {
    struct Item: Decodable {
        var label: String
        var kind: String
        var options: [String]?
        var required: Bool?
        var purpose: String?
        var count: Int?
        var instructions: String?
        var condition: String?
        var page: Int?
    }

    var id: String
    var path: String
    var title: String
    var documentType: String
    var inputMode: String
    var pageCount: Int
    var items: [Item]
    var excludeFromQuestions: [String]
    var alternateInputs: [String]?
    var consentParagraphsInOrder: [String]?
    var reviewSeparately: [String]?

    /// The PDF and its alternates (a photo, a Word file), as resource names.
    var inputs: [String] {
        ([path] + (alternateInputs ?? [])).map { ($0 as NSString).lastPathComponent }
    }

    /// The kit's cases, from the test bundle.
    static func all(in bundle: Bundle) throws -> [FormImportKitCase] {
        struct Kit: Decodable { var cases: [FormImportKitCase] }
        guard let url = bundle.url(forResource: "kit-gabarito", withExtension: "json") else { return [] }
        return try JSONDecoder().decode(Kit.self, from: Data(contentsOf: url)).cases
    }
}
