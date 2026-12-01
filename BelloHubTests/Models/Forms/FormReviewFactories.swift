//
//  FormReviewFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

// Factories for the answer review's tests (FORMS-C, D133), on the skin form of CustomFormFactories.

/// Tight and flaky (2) + Forehead and Cheeks (1 + 1) + Yes (3) = 7 of 8 points: the second range ("R2").
let reviewedAnswers = makeAnswers([(10, choices(13)), (20, choices(21, 22)), (30, .choices([FormOption.yesID]))])

/// A bit tight (1) + Cheeks (1) + No (0) = 2 points: the first range ("R1").
let earlierAnswers = makeAnswers([(10, choices(12)), (20, choices(22)), (30, .choices([FormOption.noID]))])

let reviewWords = FormReviewContent.Words(
    option: { id, text in id == FormOption.yesID ? "Yes" : id == FormOption.noID ? "No" : text },
    number: { String(format: "%g", $0) },
    rangeName: { range, index in range.name.isEmpty ? "Range \(index + 1)" : range.name }
)

/// Version 2 of the skin form: one more question ("Right after washing?"), worth 2 points.
func makeSkinFormV2() -> CustomForm {
    var form = makeSkinForm(version: 2)
    form.questions.append(makeQuestion(60, text: "Right after washing?", options: [
        makeOption(61, "Tight", total: 2), makeOption(62, "Fine")
    ]))
    return form
}

func makeAnswer(
    _ answers: [FormAnswer], version: Int = 1, clientID: UUID = makeID(500), formID: UUID = makeID(1),
    submittedAt: Date = formsNow, reviewedAt: Date? = nil, id: UUID = UUID()
) -> FormResponse {
    FormResponse(
        id: id, clientID: clientID, formID: formID, version: version, answers: answers, linkID: nil,
        sourceItemID: id.uuidString, submittedAt: submittedAt, receivedAt: submittedAt, reviewedAt: reviewedAt
    )
}

func makeFieldEntry(_ key: String = "routine", name: String = "Home routine", value: String) -> RecordFieldEntry {
    RecordFieldEntry(key: key, name: name, kind: .text, value: value)
}
