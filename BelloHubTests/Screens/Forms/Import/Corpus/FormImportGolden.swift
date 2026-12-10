//
//  FormImportGolden.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// What a fixture of the import corpus should give, written by hand from the document (form import fidelity,
/// docs/plans/form-import-fidelity-2026-12.md), and the same shape built from a draft, so the two compare item by item.
struct FormImportGolden: Codable, Equatable {
    struct Item: Codable, Equatable {
        var kind: String
        var text: String
        var level: Int?
        var input: String?
        var options: [String]?
        var details: Bool?
        var count: Int?
        var labels: [String]?
        var required: Bool?
        var professional: Bool?
        var addition: Bool?
        var review: String?
    }

    var file: String
    var source: String
    var title: String?
    var details: String?
    var items: [Item]

    /// The document's own questions: not sections and not added photo requests.
    var questionCount: Int {
        items.filter { $0.kind != "section" && $0.addition != true && $0.professional != true }.count
    }

    init(file: String, source: String, title: String?, details: String?, items: [Item]) {
        self.file = file
        self.source = source
        self.title = title
        self.details = details
        self.items = items
    }

    /// The draft in the golden's shape: only what the document decides, never ids.
    init(file: String, source: FormLayout.Source, draft: FormImportDraft) {
        self.file = file
        self.source = source.rawValue
        title = draft.title
        details = draft.details.isEmpty ? nil : draft.details
        items = draft.questions.map(Self.item)
    }

    private static func item(_ imported: FormImportQuestion) -> Item {
        let question = imported.question
        var item = Item(kind: question.kind.rawValue, text: question.text)
        item.level = question.section?.level
        item.input = question.input?.rawValue
        if question.kind.hasOwnOptions { item.options = question.options.map(\.text) }
        item.details = question.asksDetails ? true : nil
        item.count = question.photo?.count
        item.labels = question.photo?.labels
        if question.kind == .photoRequest, !question.isRequired { item.required = false }
        item.professional = question.isForProfessional ? true : nil
        item.addition = imported.isAddition ? true : nil
        item.review = imported.review?.rawValue
        return item
    }
}

extension FormImportGolden.Item {
    init(kind: String, text: String) {
        self.kind = kind
        self.text = text
    }
}
