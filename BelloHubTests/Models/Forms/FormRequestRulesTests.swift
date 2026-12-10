//
//  FormRequestRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormRequestRules")
struct FormRequestRulesTests {
    private func photo(_ id: Int, count: Int = 1, purpose: PhotoKind = .before) -> CustomFormQuestion {
        CustomFormQuestion(
            id: makeID(id), text: "Your skin today", kind: .photoRequest,
            photo: FormPhotoRequest(purpose: purpose, count: count, showsTips: true)
        )
    }

    private func file(_ id: Int, count: Int = 1) -> CustomFormQuestion {
        CustomFormQuestion(
            id: makeID(id), text: "Recent exams", kind: .fileRequest, file: FormFileRequest(count: count)
        )
    }

    @Test("The request kinds are stored and published as photo and file, after the five before them")
    func rawValues() {
        #expect(FormQuestionKind.allCases.map(\.rawValue)
                == ["text", "single", "multiple", "number", "yesNo", "photo", "file", "section", "signature"])
        #expect(FormQuestionKind.photoRequest.isRequest && FormQuestionKind.fileRequest.isRequest)
        #expect(!FormQuestionKind.photoRequest.hasOptions && !FormQuestionKind.fileRequest.canScore)
        #expect(FormQuestionKind.allCases.filter(\.isRequest) == [.photoRequest, .fileRequest])
        #expect(!FormsWording.kinds.contains(.photoRequest), "the editor offers them through their own tiles (F2)")
    }

    @Test("A photo request asks for 1 to 6 photos and a file request for 1 to 3; counts outside are brought back")
    func counts() {
        #expect(FormRequestRules.normalized(photo(1, count: 0)).photo?.count == 1)
        #expect(FormRequestRules.normalized(photo(1, count: 9)).photo?.count == 6)
        #expect(FormRequestRules.normalized(photo(1, count: 3)).photo?.count == 3)
        #expect(FormRequestRules.normalized(file(2, count: 7)).file?.count == 3)
        #expect(FormRequestRules.normalized(file(2, count: -1)).file?.count == 1)
        #expect(FormRequestRules.itemCount(of: photo(1, count: 9)) == 6)
        #expect(FormRequestRules.itemCount(of: makeQuestion(3, .text)) == 0)
    }

    @Test("Each kind carries only its own request: a photo request gets one, other kinds lose theirs")
    func requestFollowsKind() {
        let bare = CustomFormQuestion(text: "Your hair today", kind: .photoRequest)
        let made = FormRequestRules.normalized(bare)
        #expect(made.photo == FormPhotoRequest(purpose: .before, count: 1, showsTips: true) && made.file == nil)

        let switched = CustomFormRules.withKind(.text, photo(1))
        #expect(switched.photo == nil && switched.file == nil && switched.options.isEmpty)

        let toFile = CustomFormRules.withKind(.fileRequest, makeQuestion(4, options: [makeOption(1, "A")]))
        #expect(toFile.file?.count == 1 && toFile.photo == nil && toFile.options.isEmpty)
        #expect(CustomFormRules.issue(of: toFile) == nil)
    }

    @Test("A form asks for at most 20 photos and files in all; the 21st stops the save")
    func formLimit() {
        let fits = [photo(1, count: 6), photo(2, count: 6), photo(6, count: 5), file(3, count: 3)]
        #expect(FormRequestRules.itemCount(of: fits) == 20)
        #expect(!FormRequestRules.canAdd(1, to: fits))
        #expect(FormRequestRules.canAdd(1, to: Array(fits.dropLast())))
        #expect(FormRequestRules.asksForItems(fits) && !FormRequestRules.asksForItems([makeQuestion(5, .text)]))

        let tooMany = CustomForm(title: "Before your session", questions: fits + [file(4)], createdAt: formsNow)
        #expect(CustomFormRules.saveIssues(tooMany).contains(.tooManyItems))
        let fine = CustomForm(title: "Before your session", questions: fits, createdAt: formsNow)
        #expect(CustomFormRules.saveIssues(fine).isEmpty)
    }

    @Test("The published question carries its request, and nothing else is added to the page's JSON")
    func published() throws {
        let form = CustomForm(
            title: "Facial assessment",
            questions: [makeQuestion(1, .text), photo(2, count: 2, purpose: .progress), file(3)], createdAt: formsNow
        )
        let projection = PublicForm(form)
        #expect(projection.questions[1].photo == FormPhotoRequest(purpose: .progress, count: 2, showsTips: true))
        #expect(projection.questions[2].file == FormFileRequest(count: 1))
        #expect(projection.questions[0].photo == nil && projection.questions[0].file == nil)

        let json = try #require(String(bytes: try JSONEncoder().encode(projection), encoding: .utf8))
        #expect(json.contains(#""photo":{"#) && json.contains(#""purpose":"progress""#))
        #expect(json.contains(#""kind":"file""#) && json.contains(#""file":{"count":1}"#))
        #expect(!json.contains("null"), "a question without a request has no photo or file key at all")
    }

    @Test("How to take the photos (D199): trimmed, capped in UTF-16 units like the server, published only when written")
    func photoDetails() throws {
        #expect(FormRequestRules.cleanedDetails("  In daylight \n") == "In daylight")
        #expect(FormRequestRules.cleanedDetails(" \n ") == nil && FormRequestRules.cleanedDetails(nil) == nil)
        let emoji = String(repeating: "🙂", count: 200)
        let capped = try #require(FormRequestRules.cleanedDetails(emoji))
        #expect(capped.utf16.count == FormRequestRules.maxPhotoDetailsCharacters && capped.count == 120)

        var question = photo(2, count: 1)
        question.photo?.details = "  From the front  "
        #expect(CustomFormRules.cleaned(question).photo?.details == "From the front")
        let form = CustomForm(title: "Face", questions: [CustomFormRules.cleaned(question)], createdAt: formsNow)
        let json = try #require(String(bytes: try JSONEncoder().encode(PublicForm(form)), encoding: .utf8))
        #expect(json.contains(#""details":"From the front""#))
        let old = #"{"purpose":"before","count":1,"showsTips":true}"#
        #expect(try JSONDecoder().decode(FormPhotoRequest.self, from: Data(old.utf8)).details == nil)
    }

    @Test("A question stored before D188 reads with no request, and a request round-trips")
    func coding() throws {
        let old = #"{"id":"00000000-0000-4000-8000-000000000001","text":"How is it?","kind":"text","# +
            #""isRequired":true,"options":[]}"#
        let decoded = try JSONDecoder().decode(CustomFormQuestion.self, from: Data(old.utf8))
        #expect(decoded.photo == nil && decoded.file == nil)

        let question = photo(7, count: 2, purpose: .after)
        let back = try JSONDecoder().decode(CustomFormQuestion.self, from: JSONEncoder().encode(question))
        #expect(back == question)
    }

    @Test("A template question of kind photo takes its purpose, count and tips from the file")
    func templateStructure() throws {
        let json = #"{"templates":[{"key":"t","questions":[{"key":"q","kind":"photo","purpose":"after","count":6}]}]}"#
        let file = try JSONDecoder().decode(FormTemplateStructureFile.self, from: Data(json.utf8))
        let question = try #require(file.templates.first?.questions.first)
        #expect(question.purpose == "after" && question.count == 6 && question.showsTips == nil)
    }
}
