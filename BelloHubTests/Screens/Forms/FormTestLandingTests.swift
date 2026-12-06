//
//  FormTestLandingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormTestLanding")
struct FormTestLandingTests {
    @Test("Photos land in the visit with their purpose, files in Documents; questions land nowhere")
    func lines() {
        var form = makeSkinForm()
        form.questions.append(CustomFormQuestion(
            id: makeID(70), text: "Face", kind: .photoRequest, photo: FormPhotoRequest(purpose: .progress, count: 3)
        ))
        form.questions.append(CustomFormQuestion(
            id: makeID(71), text: "Exams", kind: .fileRequest, file: FormFileRequest(count: 2)
        ))
        let lines = FormTestLanding.lines(for: form)
        #expect(lines.map(\.id) == [makeID(70), makeID(71)])
        #expect(lines.map(\.place) == [.photos(.progress), .documents])
        #expect(lines.map(\.count) == [3, 2])
        let english = Locale(identifier: "en")
        #expect(FormTestLanding.words(lines[0], locale: english).contains("3"))
        #expect(FormTestLanding.words(lines[1], locale: english).contains("2"))
        #expect(FormTestLanding.lines(for: makeSkinForm()).isEmpty)
    }
}
