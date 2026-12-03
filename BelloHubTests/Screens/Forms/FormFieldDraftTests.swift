//
//  FormFieldDraftTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The client field a question suggests: its words, its type and its answers, inside what a field can hold.
@Suite("FormFieldDraft")
struct FormFieldDraftTests {
    private func draft(
        _ kind: FormQuestionKind, _ text: String = "How often?", options: [String] = []
    ) -> RecordFieldDraft {
        let question = CustomFormQuestion(text: text, kind: kind, options: options.map { FormOption(text: $0) })
        return FormFieldDraft.make(question: question, optionText: \.text)
    }

    @Test("A choice question brings its name, its type and its answers")
    func choice() {
        let made = draft(.singleChoice, "Did you use sunscreen?", options: ["Every day", "Sometimes", "Hardly ever"])
        #expect(made.name == "Did you use sunscreen")
        #expect(made.kind == .choice)
        #expect(made.answers == ["Every day", "Sometimes", "Hardly ever"])
        #expect(draft(.multipleChoice, options: ["A", "B"]).kind == .multiChoice)
    }

    @Test("A question with no answers of hers brings none", arguments: [
        (FormQuestionKind.text, RecordFieldKind.text), (.number, .number), (.yesNo, .yesNo)
    ])
    func noAnswers(kind: FormQuestionKind, expected: RecordFieldKind) {
        let made = draft(kind, options: ["Yes", "No"])
        #expect(made.kind == expected)
        #expect(made.answers.isEmpty)
    }

    @Test("The name drops the question mark of every language and ends at a whole word", arguments: [
        ("¿Usó protector solar?", "Usó protector solar"), ("هل استخدمتِ واقي الشمس؟", "هل استخدمتِ واقي الشمس"),
        ("  Sleep  hours ?", "Sleep hours"),
        ("Since the last visit, have you changed any product you use?", "Since the last visit, have you changed"),
        ("Over the past week and today at home, how was it?", "Over the past week and today at home")
    ])
    func name(text: String, expected: String) {
        #expect(FormFieldDraft.name(from: text) == expected)
        #expect(FormFieldDraft.name(from: text).count <= RecordTemplateEditor.maximumNameLength)
    }

    @Test("One word longer than a name can be leaves the name for her to write")
    func tooLong() {
        #expect(FormFieldDraft.name(from: String(repeating: "a", count: 50)).isEmpty)
    }
}
