//
//  FormItemRules.swift
//  BelloHub
//

/// What the "Add" menus offer (D188; forms plan F4 and F3c-mais, D225), with no IO: the builder's and the import
/// review's menu both add a question, a section, photos, files or a signature, each only while the form has room for
/// it (150 questions, 60 sections, 2 signatures, the photo and file counts of `FormRequestLimits`), and each opens its
/// editor on the same blank item. One owner, so both menus stop at the same caps as the server.
enum FormItemRules {
    static func canAdd(_ item: FormItemKind, to questions: [CustomFormQuestion]) -> Bool {
        switch item {
        case .question:
            return CustomFormRules.questionCount(questions) < CustomFormRules.maxQuestions
        case .section:
            return questions.count - CustomFormRules.questionCount(questions) < CustomFormRules.maxSections
        case .photos, .files:
            guard let kind = item.requestKind else { return false }
            return FormRequestLimits.canAdd(kind, to: questions)
        case .signature:
            return CustomFormRules.questionCount(questions) < CustomFormRules.maxQuestions
                && questions.filter { $0.kind == .signature }.count < CustomFormRules.maxSignatures
        }
    }

    /// The blank item its editor opens on, or nil when it no longer fits: a question on one choice, a top-level
    /// section, a request as `FormRequestLimits` starts it, a required signature.
    static func newItem(_ item: FormItemKind, in questions: [CustomFormQuestion]) -> CustomFormQuestion? {
        guard canAdd(item, to: questions) else { return nil }
        switch item {
        case .question:
            return CustomFormRules.withKind(.singleChoice, CustomFormQuestion(text: "", kind: .text))
        case .section:
            return CustomFormQuestion(text: "", kind: .section, isRequired: false, section: FormSectionHeading())
        case .photos, .files:
            return item.requestKind.flatMap { FormRequestLimits.newRequest($0, in: questions) }
        case .signature:
            return CustomFormQuestion(text: "", kind: .signature, isRequired: true)
        }
    }
}
