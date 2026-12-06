//
//  FormTemplateStructureFile.swift
//  BelloHub
//

/// The shape of `formtemplates.json`: keys, answer types, values and range starts, the same in every language
/// (`FormTemplateLibrary.decode`).
struct FormTemplateStructureFile: Decodable {
    struct Indicator: Decodable {
        let key: String
        let starts: [Int]
    }
    struct Option: Decodable {
        let key: String
        let values: [String: Int]?
    }
    struct Question: Decodable {
        let key: String
        let kind: String
        let required: Bool?
        let options: [Option]?
        /// `photo` questions (D188): "before", "progress" or "after" (Before when absent or unknown).
        let purpose: String?
        /// `photo` and `file` questions: how many (1 when absent; kept within `FormRequestRules`).
        let count: Int?
        /// `photo` questions: whether the page shows photo tips (on when absent).
        let showsTips: Bool?
    }
    struct Template: Decodable {
        let key: String
        let professions: [String]?
        let scoresPoints: Bool?
        let indicators: [Indicator]?
        let questions: [Question]
    }
    let templates: [Template]
}
