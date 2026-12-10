//
//  FormResponseRulesTests+Signature.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A signature step's answer (C5) is kept with its name and drawing, on a link or in person (P4); a blank name or a
/// drawing that is not one is no answer.
extension FormResponseRulesTests {
    @Test("A signature step keeps its name and drawing; a blank name or a broken drawing is dropped")
    func signatureAnswers() {
        let question = CustomFormQuestion(id: makeID(90), text: "I confirm.", kind: .signature)
        let signed = CustomForm(formID: makeID(91), title: "Signed", questions: [question], createdAt: formsNow)
        func answer(_ name: String, png: String) -> [FormAnswer] {
            [FormAnswer(questionID: question.id, value: .signature(FormSignatureAnswer(
                name: name, png: png, textHash: ConsentTextHash.hash(of: question.text)
            )))]
        }
        let good = tinySignaturePNG.base64EncodedString()
        let kept = FormResponseRules.kept(answer("  Ana Costa ", png: good), for: signed)
        if case .signature(let value) = kept.first?.value {
            #expect(value.name == "Ana Costa" && value.png == good)
        } else {
            Issue.record("the signature was dropped")
        }
        #expect(FormResponseRules.kept(answer("  ", png: good), for: signed).isEmpty)
        #expect(FormResponseRules.kept(answer("Ana", png: "not base64"), for: signed).isEmpty)
    }
}
