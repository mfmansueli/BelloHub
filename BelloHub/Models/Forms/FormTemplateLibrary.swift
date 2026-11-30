//
//  FormTemplateLibrary.swift
//  BelloHub
//

import Foundation

/// The profession templates of her own forms in one language (D122). Data, not code: the structure (keys, answer
/// types, values, range starts, professions) is `Resources/FormTemplates/formtemplates.json`, the same for every
/// language, and the words are `formtemplates-<localization>.json` (`scripts/check-form-templates.sh` keeps them
/// in step). Pure: the bundle loader is in `Managers/Forms/`.
struct FormTemplateLibrary: Sendable, Equatable {
    enum LoadError: Error, Equatable {
        case malformed
        case empty
        case missingResource
    }

    let localization: String
    /// Profession templates first, in file order, then the ones for every profession.
    let templates: [FormTemplate]

    func template(_ key: String) -> FormTemplate? {
        templates.first { $0.key == key }
    }

    /// What she is offered: the templates of her professions, then the ones for every profession. A professional
    /// with no profession yet is offered what `other` gets.
    func templates(for professions: [ProfessionID]) -> [FormTemplate] {
        let own = professions.isEmpty ? [ProfessionID.other] : professions
        let specific = templates.filter { !$0.professions.isEmpty && $0.professions.contains { own.contains($0) } }
        return specific + templates.filter(\.professions.isEmpty)
    }

    // MARK: - Decoding

    private struct Structure: Decodable {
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

    private struct Words: Decodable {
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

    /// Builds the library from the structure file and one language's words. A template whose words are missing in
    /// that language is left out rather than shown half in another language; a question kind this version does not
    /// know drops the question, so an old app never asks something it cannot read back.
    static func decode(structure: Data, words: Data) throws -> FormTemplateLibrary {
        let shape: Structure
        let text: Words
        do {
            shape = try JSONDecoder().decode(Structure.self, from: structure)
            text = try JSONDecoder().decode(Words.self, from: words)
        } catch {
            throw LoadError.malformed
        }
        let rangeNames = text.rangeNames ?? []
        let templates = shape.templates.compactMap { template -> FormTemplate? in
            guard let words = text.templates[template.key] else { return nil }
            return build(template, words: words, rangeNames: rangeNames)
        }
        guard !templates.isEmpty else { throw LoadError.empty }
        let ordered = templates.filter { !$0.professions.isEmpty } + templates.filter(\.professions.isEmpty)
        return FormTemplateLibrary(localization: text.localization, templates: ordered)
    }

    private static func build(
        _ template: Structure.Template, words: Words.Template, rangeNames: [String]
    ) -> FormTemplate? {
        var indicatorIDs: [String: UUID] = [:]
        let indicators = (template.indicators ?? []).map { indicator in
            let id = UUID()
            indicatorIDs[indicator.key] = id
            let ranges = indicator.starts.enumerated().map { index, start in
                FormRange(start: start, name: rangeNames.indices.contains(index) ? rangeNames[index] : "")
            }
            return FormIndicator(id: id, name: words.indicators?[indicator.key] ?? "", ranges: ranges)
        }
        var questions: [CustomFormQuestion] = []
        for question in template.questions {
            guard let kind = FormQuestionKind(rawValue: question.kind),
                  let questionWords = words.questions[question.key] else { continue }
            let options = (question.options ?? []).map { option in
                let values = (option.values ?? [:]).compactMap { key, points in
                    indicatorIDs[key].map { FormOptionValue(indicatorID: $0, points: points) }
                }
                return (key: option.key, values: values)
            }
            questions.append(makeQuestion(kind: kind, required: question.required ?? true,
                                          text: questionWords, options: options))
        }
        guard !questions.isEmpty, !words.title.isEmpty else { return nil }
        let form = CustomForm(
            title: words.title, details: words.details ?? "", questions: questions,
            scoresPoints: template.scoresPoints ?? false, indicators: indicators, templateKey: template.key,
            createdAt: Date(timeIntervalSince1970: 0)
        )
        return FormTemplate(
            key: template.key, professions: (template.professions ?? []).compactMap(ProfessionID.init(rawValue:)),
            form: form
        )
    }

    /// A yes/no question takes the fixed pair, with the values the file gives "yes" and "no".
    private static func makeQuestion(
        kind: FormQuestionKind, required: Bool, text: Words.Question,
        options: [(key: String, values: [FormOptionValue])]
    ) -> CustomFormQuestion {
        let values = Dictionary(options.map { ($0.key, $0.values) }) { first, _ in first }
        let built: [FormOption]
        switch kind {
        case .yesNo:
            built = [
                FormOption(id: FormOption.yesID, text: "", values: values["yes"] ?? []),
                FormOption(id: FormOption.noID, text: "", values: values["no"] ?? []),
            ]
        case .singleChoice, .multipleChoice:
            built = options.compactMap { option in
                guard let words = text.options?[option.key] else { return nil }
                return FormOption(text: words, values: option.values)
            }
        case .text, .number:
            built = []
        }
        return CustomFormQuestion(text: text.text, kind: kind, isRequired: required, options: built)
    }
}
