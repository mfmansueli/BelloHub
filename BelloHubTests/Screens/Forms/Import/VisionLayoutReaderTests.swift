//
//  VisionLayoutReaderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

/// The pure part of reading pictures (form import fidelity, scans): how the line reader's finds are added to the
/// document reader's, how a misread line is carried to the question, and when a recognized line is no heading.
@Suite("VisionLayoutReader")
struct VisionLayoutReaderTests {
    private func run(_ text: String, left: CGFloat = 40, top: CGFloat, width: CGFloat = 300, confidence: Double = 1)
        -> FormLayout.Run {
        FormLayout.Run(text: text, frame: CGRect(x: left, y: top, width: width, height: 12), confidence: confidence)
    }

    private func recognized(_ lines: [FormLayout.Line]) -> FormLayout {
        FormLayout(pages: [FormLayout.Page(lines: lines)], source: .recognized)
    }

    @Test("The line reader adds only the lines the document reader did not cover")
    func missing() {
        let read = [run("1. Do you have allergies?", top: 100), run("2. Do you smoke?", top: 130)]
        let found = [
            run("1. Do you have allergies?", left: 44, top: 101, width: 290),
            run("( ) Yes ( ) No", top: 115),
            run("3. Any medication?", top: 160)
        ]
        #expect(VisionLayoutReader.missing(found, from: read).map(\.text) == ["( ) Yes ( ) No", "3. Any medication?"])
        #expect(VisionLayoutReader.missing(found, from: []).count == 3)
    }

    @Test("A line is as sure as its least sure run, and a question as its least sure line")
    func misread() {
        let lines = VisionLayoutReader.lines(from: [
            run("Name:", top: 60, width: 60), run("Rotina de manhã e à noite", top: 100),
            run("Como sua pele acorda?", top: 130, confidence: 0.3)
        ])
        #expect(lines.map(\.confidence) == [1, 1, 0.3])
        let draft = FormLayoutParser.draft(from: recognized(lines))
        let misread = draft.questions.filter(\.isMisread).map(\.question.text)
        #expect(misread == ["Como sua pele acorda?"])
    }

    @Test("A tall recognized line that goes on after a colon is no heading; a heading with commas still is")
    func recognizedHeadings() {
        func line(_ text: String) -> FormLayout.Line {
            FormLayout.Line(text: text, frame: CGRect(x: 40, y: 100, width: 400, height: 16), fontSize: 16)
        }
        let long = line(
            "Preenchimento profissional: Registrar distribuição, simetria, lesões predominantes, grau quando"
        )
        #expect(!FormLayoutLines.isHeading(long, body: 12, bodyIsBold: false, isRecognized: true))
        #expect(FormLayoutLines.isHeading(line("Rotina de manhã e à noite"), body: 12, bodyIsBold: false,
                                          isRecognized: true))
        #expect(FormLayoutLines.isHeading(line("Maquiagem, protetor, cabelo e atrito"), body: 12, bodyIsBold: false,
                                          isRecognized: true))
    }

    @Test("Her block's first line, misread as tall, goes on with its lowercase second line as one item of hers (C6)")
    func professionalBlock() {
        let lines = [
            FormLayout.Line(
                text: "1. Tem alergias? ( ) Sim ( ) Não", frame: CGRect(x: 40, y: 60, width: 400, height: 12)
            ),
            FormLayout.Line(
                text: "Preenchimento profissional: Registrar distribuição, simetria, lesões predominantes, grau quando",
                frame: CGRect(x: 40, y: 100, width: 500, height: 16)
            ),
            FormLayout.Line(
                text: "avaliável, intensidade da inflamação, textura e tipos de cicatriz.",
                frame: CGRect(x: 40, y: 118, width: 480, height: 12)
            )
        ]
        let draft = FormLayoutParser.draft(from: recognized(lines))
        let hers = draft.questions.filter(\.question.isForProfessional)
        #expect(hers.count == 1)
        #expect(hers.first?.question.kind == .text)
        #expect(hers.first?.question.text.hasSuffix("tipos de cicatriz.") == true)
    }

    @Test("A page taller than wide is read in two overlapping halves; each line is kept by one half only")
    func bands() {
        #expect(VisionLayoutReader.bands(width: 1000, height: 1000) == [.whole])
        let halves = VisionLayoutReader.bands(width: 1784, height: 2524)
        #expect(halves.count == 2)
        #expect(halves[0].bottom > halves[1].top + 0.2)
        for middle in stride(from: 0.0, through: 1.0, by: 0.01) {
            #expect(halves.filter { $0.keeps(middle: middle) }.count == 1, "middle \(middle)")
            let owner = halves.first { $0.keeps(middle: middle) }
            // The band that keeps a line sees it whole: its middle is well inside the band.
            if let owner, owner.top > 0 { #expect(middle - owner.top > 0.1) }
            if let owner, owner.bottom < 1 { #expect(owner.bottom - middle > 0.1) }
        }
    }
}
