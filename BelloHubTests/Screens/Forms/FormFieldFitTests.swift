//
//  FormFieldFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Where an answer fits in her client fields, and what the field would say: nothing it already says is ever lost.
@Suite("FormFieldFit")
struct FormFieldFitTests {
    private let english = Locale(identifier: "en_US")

    private func row(_ kind: RecordFieldKind, value: String? = nil, options: [String] = []) -> ClientFieldRows.Row {
        let setting = RecordFieldSetting(
            profession: .esthetician, key: "field", customName: "Field", isOn: true, kind: kind, options: options,
            place: .client
        )
        let entry = value.map { RecordFieldEntry(key: "field", name: "Field", kind: kind, value: $0) }
        return ClientFieldRows.Row(key: "field", name: "Field", setting: setting, entry: entry)
    }

    private func fit(_ answer: FormAnswerValue, _ words: String, in row: ClientFieldRows.Row) -> FormFieldFit {
        FormFieldFit.make(answer: answer, words: words, field: row, locale: english)
    }

    @Test("A written field takes any answer, after what it already says and never twice")
    func text() {
        #expect(fit(choices(12), "A bit tight", in: row(.text)) == .fits(value: "A bit tight"))
        let written = row(.text, value: "Uses SPF")
        #expect(fit(choices(12), "A bit tight", in: written) == .fits(value: "Uses SPF; A bit tight"))
        #expect(fit(choices(12), "a bit tight", in: row(.text, value: "A bit tight")) == .fits(value: "A bit tight"))
    }

    @Test("Only the whole answer counts as already there, not a word that contains it")
    func wholeAnswer() {
        #expect(fit(choices(12), "No", in: row(.text, value: "None known")) == .fits(value: "None known; No"))
        #expect(fit(choices(12), "Happy", in: row(.text, value: "Unhappy")) == .fits(value: "Unhappy; Happy"))
        #expect(fit(choices(12), "no", in: row(.text, value: "Soap; No; Gel")) == .fits(value: "Soap; No; Gel"))
    }

    @Test("A number field takes only a number")
    func number() {
        #expect(fit(.number(2.5), "2.5", in: row(.number)) == .fits(value: "2.5"))
        #expect(fit(.text("3"), "3", in: row(.number)) == .fits(value: "3"))
        #expect(fit(.text("three"), "three", in: row(.number)) == .onlyNumber)
        #expect(fit(choices(12), "A bit tight", in: row(.number)) == .onlyNumber)
    }

    @Test("A choice field takes only one of its options, whatever the case or accents")
    func choice() {
        let field = row(.choice, options: ["Oily", "Séche"])
        #expect(fit(choices(12), "seche", in: field) == .fits(value: "Séche"))
        #expect(fit(choices(12), "Tight", in: field) == .onlyOptions(["Oily", "Séche"]))
    }

    @Test("A field of several options keeps what is marked and adds the answers that are its options")
    func several() {
        let field = row(.multiChoice, value: "Cheeks", options: ["Forehead", "Cheeks"])
        let fitted = fit(choices(21, 24), "Forehead, Nowhere", in: field)
        #expect(TreatmentAnswerFormat.items(fitted.value ?? "") == ["Cheeks", "Forehead"])
    }

    @Test("A field of several options with none of the answers says why instead of staying silent")
    func severalWithNoMatch() {
        let field = row(.multiChoice, value: "Cheeks", options: ["Forehead", "Cheeks"])
        let none = fit(choices(24), "Nowhere", in: field)
        #expect(none == .nothingMatches(["Forehead", "Cheeks"]) && none.value == nil)
        let onlyOne = FormFieldFit.onlyOptions(["Forehead", "Cheeks"])
        #expect(none.reason(locale: english) == onlyOne.reason(locale: english))
        let empty = FormFieldFit.nothingMatches([]).reason(locale: english)
        #expect(empty == LocalizedStringResource("formRemember.noOptions").resolved(in: english))
        #expect(FormFieldFit.fits(value: "Soap").reason(locale: english) == nil)
    }

    @Test("An option with a comma inside is one option")
    func commaInside() {
        let field = row(.multiChoice, options: ["Yes", "Yes, often", "Cheeks"])
        let fitted = fit(choices(21, 24), "Yes, often, cheeks", in: field)
        #expect(TreatmentAnswerFormat.items(fitted.value ?? "") == ["Yes, often", "Cheeks"])
        #expect(TreatmentAnswerFormat.items(fit(choices(21), "Yes", in: field).value ?? "") == ["Yes"])
    }

    @Test("A yes or no field takes only yes or no")
    func yesNo() {
        #expect(fit(.choices([FormOption.yesID]), "Yes", in: row(.yesNo)) == .fits(value: RecordFieldEntry.yes))
        #expect(fit(.choices([FormOption.noID]), "No", in: row(.yesNo)) == .fits(value: RecordFieldEntry.no))
        #expect(fit(.text("yes"), "yes", in: row(.yesNo)) == .onlyYesNo)
    }

    @Test("The day a field was kept from an answer shows only while it still says it")
    func rememberedSource() {
        let before = makeFieldEntry(value: "Soap")
        let after = makeFieldEntry(value: "Gel")
        var answer = makeAnswer(reviewedAnswers)
        answer.fieldUpdates = [FormFieldUpdate(before: before, after: after, at: formsNow, operationID: makeID(800))]
        #expect(FormRememberedSource.dates(of: [after], responses: [answer]) == ["routine": formsNow])
        #expect(FormRememberedSource.dates(of: [before], responses: [answer]).isEmpty, "changed since")
        #expect(FormRememberedSource.dates(of: [after], responses: []).isEmpty)
    }
}
