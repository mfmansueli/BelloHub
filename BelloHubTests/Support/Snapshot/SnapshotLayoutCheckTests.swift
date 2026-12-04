//
//  SnapshotLayoutCheckTests.swift
//  BelloHubTests
//

import CoreGraphics
import Testing

@Suite("SnapshotLayoutCheck")
struct SnapshotLayoutCheckTests {
    @Test("Texts side by side or stacked closely do not overlap")
    func touching() {
        let texts = [
            makeText(0, "Title", CGRect(x: 0, y: 0, width: 100, height: 20)),
            makeText(1, "Subtitle", CGRect(x: 0, y: 19, width: 100, height: 20)),
            makeText(2, "Count", CGRect(x: 100.5, y: 0, width: 30, height: 20))
        ]
        #expect(SnapshotLayoutCheck.defects(texts: texts, contentSize: CGSize(width: 140, height: 40), width: 335)
            .isEmpty)
    }

    @Test("Lines that cross by more than the tolerance overlap")
    func crossing() {
        let texts = [
            makeText(0, "Badge", CGRect(x: 80, y: 0, width: 40, height: 16)),
            makeText(1, "Title", CGRect(x: 0, y: 10, width: 100, height: 20))
        ]
        let defects = SnapshotLayoutCheck.defects(texts: texts, contentSize: CGSize(width: 120, height: 30), width: 335)
        #expect(defects.map(\.kind) == [.overlap("“Title”")])
        #expect(defects.first?.indices == [0, 1])
    }

    @Test("The same words in the same box are one text drawn twice")
    func duplicate() {
        let box = CGRect(x: 0, y: 0, width: 80, height: 20)
        let texts = [makeText(0, "Done", box), makeText(1, "Done", box)]
        #expect(SnapshotLayoutCheck.defects(texts: texts, contentSize: box.size, width: 335).isEmpty)
    }

    @Test("The hidden words that measure a label are no overlap; another text over the label still is")
    func measuredWords() {
        let label = SnapshotText(
            index: 0, string: "Maximiliane Schwarz",
            lines: [CGRect(x: 0, y: 0, width: 90, height: 20), CGRect(x: 0, y: 20, width: 60, height: 20)],
            isTruncated: false, brokenWords: []
        )
        let texts = [
            label, makeText(1, "Maximiliane", CGRect(x: 0, y: 0, width: 90, height: 20)),
            makeText(2, "Schwarz", CGRect(x: 0, y: 0, width: 60, height: 20))
        ]
        let size = CGSize(width: 100, height: 40)
        #expect(SnapshotLayoutCheck.defects(texts: texts, contentSize: size, width: 335).isEmpty)
        let badge = makeText(3, "New", CGRect(x: 0, y: 25, width: 40, height: 16))
        let defects = SnapshotLayoutCheck.defects(texts: texts + [badge], contentSize: size, width: 335)
        #expect(defects.map(\.kind) == [.overlap("“New”")])
    }

    @Test("Cut texts, split words and texts past an edge are each a defect")
    func perText() {
        let broken = [
            SnapshotText.BrokenWord(word: "Ter|min", width: 80),
            SnapshotText.BrokenWord(word: "Donaudampf|schiff", width: 400)
        ]
        let texts = [
            SnapshotText(
                index: 0, string: "Long", lines: [CGRect(x: 0, y: 0, width: 50, height: 20)], isTruncated: true,
                brokenWords: broken
            ),
            makeText(1, "Wide", CGRect(x: 300, y: 30, width: 60, height: 20))
        ]
        let tags = SnapshotLayoutCheck.defects(texts: texts, contentSize: CGSize(width: 335, height: 50), width: 335)
            .map(\.kind.tag)
        #expect(tags == ["truncated", "brokenWord", "wordTooLong", "outsideWidth"])
    }

    /// The numbers of a drawn Arabic line of 250 pt that wraps after a space of 6 pt.
    @Test("A wrapped right-to-left line is as wide as its words, without the space at its break")
    func wrappedRightToLeft() {
        let line = CGRect(x: 56.7, y: 0, width: 199.4, height: 33)
        let runs = [CGRect(x: 50.6, y: 0, width: 6.1, height: 33), CGRect(x: 56.7, y: 0, width: 193.3, height: 30)]
        let box = SnapshotText.wordsBox(line: line, runs: runs)
        #expect(abs(box.minX - 56.7) < 0.01 && abs(box.maxX - 250) < 0.01)
        #expect(box.height == 33, "a lower run never makes the line lower")
        #expect(tags(box, width: 250).isEmpty)
        #expect(tags(line, width: 250) == ["outsideWidth"], "the box as SwiftUI measures it")
    }

    @Test("Words that hang out of a right-to-left line are still a defect, on either side")
    func realOverhang() {
        let line = CGRect(x: 60, y: 0, width: 206, height: 33)
        let past = SnapshotText.wordsBox(line: line, runs: [CGRect(x: 54, y: 0, width: 206, height: 33)])
        #expect(past.maxX == 260)
        #expect(tags(past, width: 250) == ["outsideWidth"])
        let before = SnapshotText.wordsBox(
            line: CGRect(x: -10, y: 0, width: 266, height: 33), runs: [CGRect(x: -16, y: 0, width: 266, height: 33)]
        )
        #expect(tags(before, width: 250) == ["outsideWidth"])
    }

    @Test("A line with no run keeps its own box")
    func noRuns() {
        let line = CGRect(x: 0, y: 4, width: 40, height: 20)
        #expect(SnapshotText.wordsBox(line: line, runs: []) == line)
    }

    private func tags(_ box: CGRect, width: CGFloat) -> [String] {
        SnapshotLayoutCheck.defects(
            texts: [makeText(0, "Text", box)], contentSize: CGSize(width: width, height: 33), width: width
        ).map(\.kind.tag)
    }

    @Test("A component wider than its width is a defect; an empty text is not checked")
    func component() {
        let empty = SnapshotText(index: 0, string: "", lines: [], isTruncated: false, brokenWords: [])
        let defects = SnapshotLayoutCheck.defects(
            texts: [empty], contentSize: CGSize(width: 360, height: 40), width: 335
        )
        #expect(defects.map(\.kind) == [.widerThanWidth(360)])
    }

    @Test("A finding names a text by its first words, or by its place when they could not be read")
    func names() {
        #expect(makeText(0, "Short", .zero).name == "“Short”")
        let long = String(repeating: "word ", count: 20)
        #expect(makeText(0, long, .zero).name.count == 60)
        #expect(SnapshotText(index: 3, string: nil, lines: [], isTruncated: false, brokenWords: []).name == "text #3")
    }

    private func makeText(_ index: Int, _ string: String, _ line: CGRect) -> SnapshotText {
        SnapshotText(index: index, string: string, lines: [line], isTruncated: false, brokenWords: [])
    }
}
