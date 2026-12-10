//
//  FormLayoutAnswerHeaderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

/// A picture's table of answers (kit case 05): the header becomes every row's options and the circles Vision read as
/// "0" or "O" are no text.
@Suite("FormLayoutAnswerHeader")
struct FormLayoutAnswerHeaderTests {
    private func makeLine(_ cells: [(String, CGFloat)], top: CGFloat, height: CGFloat = 10) -> FormLayout.Line {
        let runs = cells.map { text, left in
            FormLayout.Run(text: text, frame: CGRect(x: left, y: top, width: CGFloat(text.count) * 5, height: height),
                           confidence: 1)
        }
        let frame = runs.dropFirst().reduce(runs[0].frame) { $0.union($1.frame) }
        return FormLayout.Line(text: runs.map(\.text).joined(separator: " "), frame: frame, runs: runs,
                               fontSize: Double(height))
    }

    private var table: [FormLayout.Line] {
        [
            makeLine([("Sim", 256), ("Não", 290), ("Não sei", 320)], top: 236, height: 8),
            makeLine([("Uma resposta por linha", 27)], top: 241),
            makeLine([("Teve bronzeamento recente?", 27)], top: 262),
            makeLine([("0", 292)], top: 259),
            makeLine([("Tem tatuagem na área?", 28)], top: 287),
            makeLine([("0", 263), ("0", 295), ("O", 330)], top: 285),
            makeLine([("Já teve manchas após laser?", 28)], top: 313)
        ]
    }

    @Test("The header goes on its intro's line and every row gets one circle per answer")
    func rewritesTheTable() {
        let lines = FormLayoutAnswerHeader.normalized(table).sorted { $0.frame.minY < $1.frame.minY }
        #expect(lines.map(\.text) == [
            "Uma resposta por linha Sim Não Não sei",
            "Teve bronzeamento recente? ○ ○ ○",
            "Tem tatuagem na área? ○ ○ ○",
            "Já teve manchas após laser? ○ ○ ○"
        ])
    }

    @Test("Short answers under a question with no rows of questions below are left as they were")
    func leavesOptionsAlone() {
        let lines = [
            makeLine([("Método usado na última depilação", 20)], top: 194),
            makeLine([("Lâmina", 20), ("Cera", 80)], top: 206),
            makeLine([("Complemento", 20)], top: 240)
        ]
        #expect(FormLayoutAnswerHeader.normalized(lines) == lines)
    }
}
