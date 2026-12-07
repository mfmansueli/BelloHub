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
    private func run(_ text: String, x: CGFloat = 40, y: CGFloat, width: CGFloat = 300, confidence: Double = 1)
        -> FormLayout.Run {
        FormLayout.Run(text: text, frame: CGRect(x: x, y: y, width: width, height: 12), confidence: confidence)
    }

    private func recognized(_ lines: [FormLayout.Line]) -> FormLayout {
        FormLayout(pages: [FormLayout.Page(lines: lines)], source: .recognized)
    }

    @Test("The line reader adds only the lines the document reader did not cover")
    func missing() {
        let read = [run("1. Do you have allergies?", y: 100), run("2. Do you smoke?", y: 130)]
        let found = [
            run("1. Do you have allergies?", x: 44, y: 101, width: 290),
            run("( ) Yes ( ) No", y: 115),
            run("3. Any medication?", y: 160)
        ]
        #expect(VisionLayoutReader.missing(found, from: read).map(\.text) == ["( ) Yes ( ) No", "3. Any medication?"])
        #expect(VisionLayoutReader.missing(found, from: []).count == 3)
    }

    @Test("A line is as sure as its least sure run, and a question as its least sure line")
    func misread() {
        let lines = VisionLayoutReader.lines(from: [
            run("Name:", y: 60, width: 60), run("Rotina de manhã e à noite", y: 100),
            run("Como sua pele acorda?", y: 130, confidence: 0.3)
        ])
        #expect(lines.map(\.confidence) == [1, 1, 0.3])
        let draft = FormLayoutParser.draft(from: recognized(lines))
        let misread = draft.questions.filter(\.isMisread).map(\.question.text)
        #expect(misread == ["Como sua pele acorda?"])
    }

    @Test("A tall recognized line with a comma inside or more than eight words is no heading; a short one is")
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
}
