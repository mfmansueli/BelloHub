//
//  FormTemplateWordsFile.swift
//  BelloHub
//

/// The shape of `formtemplates-<localization>.json`: the words of the templates in one language
/// (`FormTemplateLibrary.decode`).
struct FormTemplateWordsFile: Decodable {
    struct Question: Decodable {
        let text: String
        let options: [String: String]?
    }

    struct Template: Decodable {
        let title: String
        let details: String?
        let indicators: [String: String]?
        let questions: [String: Question]
    }

    let localization: String
    let rangeNames: [String]?
    let templates: [String: Template]
}
