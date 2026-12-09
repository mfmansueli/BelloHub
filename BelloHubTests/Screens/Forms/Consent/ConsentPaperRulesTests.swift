//
//  ConsentPaperRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// D226, F5c: a paper consent becomes the text as printed, paragraphs kept, with its signature lines left out.
@Suite("ConsentPaperRules")
struct ConsentPaperRulesTests {
    private func makeLine(
        _ text: String, top: Double, width: Double = 500, height: Double = 11, isBold: Bool = false
    ) -> FormLayout.Line {
        FormLayout.Line(
            text: text, frame: CGRect(x: 40, y: top, width: width, height: height), fontSize: height, isBold: isBold
        )
    }

    private func makeLayout(_ pages: [[FormLayout.Line]]) -> FormLayout {
        FormLayout(pages: pages.map { FormLayout.Page(lines: $0) }, source: .recognized)
    }

    @Test("Lines are joined as the words run on; a gap, a numbered line or a short last line starts a paragraph")
    func paragraphs() {
        let layout = makeLayout([[
            makeLine("I declare that I was told about the treatment, its care and the reactions it", top: 40),
            makeLine("may cause. I told her about my allergies.", top: 56, width: 260),
            makeLine("I know the results vary from person to person and that I can ask to stop at any", top: 72),
            makeLine("time.", top: 88, width: 40),
            makeLine("1. I authorize photos for my record.", top: 120, width: 300),
            makeLine("2. I authorize her to keep this consent.", top: 136, width: 300)
        ]])
        let reading = ConsentPaperRules.reading(of: layout)
        #expect(reading.text == """
        I declare that I was told about the treatment, its care and the reactions it may cause. I told her about my \
        allergies.

        I know the results vary from person to person and that I can ask to stop at any time.

        1. I authorize photos for my record.

        2. I authorize her to keep this consent.
        """)
        #expect(reading.title == nil && reading.marks.isEmpty)
    }

    @Test("The words are never changed: only spaces and a word broken at the end of a line")
    func verbatim() {
        let layout = makeLayout([[
            makeLine("Eu,  abaixo   assinada, autorizo o proce-", top: 40),
            makeLine("dimento de limpeza de pele (sessão nº 1).", top: 56)
        ]])
        #expect(ConsentPaperRules.reading(of: layout).text
                == "Eu, abaixo assinada, autorizo o procedimento de limpeza de pele (sessão nº 1).")
    }

    @Test("A short title at the top in capitals, bold or bigger names the consent and leaves the text")
    func title() {
        let layout = makeLayout([[
            makeLine("TERMO DE CONSENTIMENTO", top: 20, width: 200),
            makeLine("Declaro que fui informada sobre o procedimento.", top: 60)
        ]])
        let reading = ConsentPaperRules.reading(of: layout)
        #expect(reading.title == "Termo de consentimento")
        #expect(reading.text == "Declaro que fui informada sobre o procedimento.")
        #expect(ConsentPaperRules.title(of: reading, fileName: "termo.pdf") == "Termo de consentimento")
        var untitled = reading
        untitled.title = nil
        #expect(ConsentPaperRules.title(of: untitled, fileName: "Termo laser.pdf") == "Termo laser")
        #expect(ConsentPaperRules.title(of: untitled, fileName: nil) == nil)
    }

    @Test("Signature, initials, date and name lines become marks, in every language, and are not copied")
    func marks() {
        let layout = makeLayout([[
            makeLine("Autorizo o procedimento descrito acima e confirmo que li este termo.", top: 40),
            makeLine("Assinatura do cliente: ______________________", top: 90),
            makeLine("Rubrica: ________", top: 120),
            makeLine("Local e data: ____________, __/__/____", top: 150),
            makeLine("Nome completo: ____________________", top: 180),
            makeLine("Data de nascimento: __/__/____", top: 210),
            makeLine("Firma", top: 240, width: 60),
            makeLine("________________________", top: 260),
            makeLine("Página 1 de 2", top: 800, width: 80)
        ]])
        let reading = ConsentPaperRules.reading(of: layout)
        #expect(reading.text == "Autorizo o procedimento descrito acima e confirmo que li este termo.")
        #expect(reading.marks.map(\.kind) == [.signature, .initials, .date, .name, .personal, .signature])
        #expect(reading.marks.first?.source == "Assinatura do cliente: ______________________")
    }

    @Test("A sentence that mentions a signature or a date stays in the text")
    func sentencesStay() {
        #expect(ConsentPaperRules.markKinds(of: "Ao assinar este termo, confirmo a data do procedimento.").isEmpty)
        #expect(ConsentPaperRules.markKinds(of: "assinatura.").isEmpty, "the end of a wrapped sentence")
        #expect(ConsentPaperRules.markKinds(of: "Riscos: vermelhidão passageira").isEmpty)
        #expect(ConsentPaperRules.markKinds(of: "Unterschrift: ________") == [.signature])
        #expect(ConsentPaperRules.markKinds(of: "Date") == [.date])
    }

    @Test("Across pages a sentence goes on; a page number is not text")
    func pages() {
        let layout = makeLayout([
            [makeLine("I declare that I was told about the treatment and its", top: 40), makeLine("2", top: 800)],
            [makeLine("care. I agree.", top: 40, width: 120)]
        ])
        #expect(ConsentPaperRules.reading(of: layout).text
                == "I declare that I was told about the treatment and its care. I agree.")
        #expect(ConsentPaperRules.isPageNumber("Page 2 of 3") && ConsentPaperRules.isPageNumber("1/4"))
        #expect(!ConsentPaperRules.isPageNumber("Session 2"))
    }

    @Test("What the import read becomes a consent with the paper's words and title")
    @MainActor
    func imported() {
        let read = FormReadText(layout: ScriptedFormTextReader.consentLayout, pageCount: 1)
        let form = ConsentEditorRules.imported(read, now: formsNow, rule: .off)
        #expect(form.title == "Consent for a skin cleansing")
        #expect(form.consent?.text.hasPrefix("I declare that I was told") == true)
        #expect(form.consent?.text.contains("Client signature") == false)
        #expect(form.consent?.hash == ConsentTextHash.hash(of: form.consent?.text ?? ""))
    }
}
