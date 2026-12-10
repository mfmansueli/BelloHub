//
//  PublicFormTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PublicForm")
struct PublicFormTests {
    private func keys(of value: Any) -> Set<String> {
        if let object = value as? [String: Any] {
            return Set(object.keys).union(object.values.flatMap { keys(of: $0) })
        }
        if let array = value as? [Any] { return Set(array.flatMap { keys(of: $0) }) }
        return []
    }

    @Test("The client's page gets questions and answers only: no values, indicators, ranges or results")
    func neverPoints() throws {
        let data = try JSONEncoder().encode(PublicForm(makeSkinForm()))
        let json = try JSONSerialization.jsonObject(with: data)
        #expect(keys(of: json) == ["formID", "version", "title", "details", "questions",
                                   "id", "text", "kind", "isRequired", "options"])
        let text = String(bytes: data, encoding: .utf8) ?? ""
        for word in ["Total", "R1", "points", "values", "indicator", "ranges", "scoresPoints", "note"] {
            #expect(!text.contains(word), "\(word) reached the public form")
        }
    }

    @Test("The questions keep their ids, kinds, order and answer ids; text and number carry no answers")
    func questions() {
        let form = makeSkinForm()
        let projection = PublicForm(form)
        #expect(projection.questions.map(\.id) == form.questions.map(\.id))
        #expect(projection.questions.map(\.kind) == [.singleChoice, .multipleChoice, .yesNo, .text, .number])
        #expect(projection.questions[0].options.map(\.text) == ["Comfortable", "A bit tight", "Tight and flaky"])
        #expect(projection.questions[2].options.map(\.id) == [FormOption.yesID, FormOption.noID])
        #expect(projection.questions[3].options.isEmpty)
        #expect(projection.questions[1].isRequired == false)
        #expect(projection.version == 1)
        #expect(projection.title == "Skin follow-up")
    }

    @Test("Kinds are published by their stored raw values")
    func kindRawValues() {
        #expect(FormQuestionKind.allCases.map(\.rawValue)
                == ["text", "single", "multiple", "number", "yesNo", "photo", "file", "section", "signature"])
        #expect(FormQuestionKind(persisted: "slider") == .text)
    }

    @Test("Answers are stored as {text}, {choices} or {number} and read back the same")
    func answerCoding() throws {
        let answers = makeAnswers([(1, .text("Serum")), (2, choices(3, 4)), (5, .number(7.5))])
        let data = try JSONEncoder().encode(answers)
        #expect(try JSONDecoder().decode([FormAnswer].self, from: data) == answers)
        let text = String(bytes: data, encoding: .utf8) ?? ""
        #expect(text.contains("\"text\":\"Serum\""))
        #expect(text.contains("\"number\":7.5"))
        #expect(!text.contains("_0"))
    }

    @Test("A version is stored and read back whole")
    func formCoding() throws {
        let form = makeSkinForm(usedAt: formsNow)
        let data = try JSONEncoder().encode(form)
        #expect(try JSONDecoder().decode(CustomForm.self, from: data) == form)
    }
}
