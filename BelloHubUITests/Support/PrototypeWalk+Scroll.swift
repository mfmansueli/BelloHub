//
//  PrototypeWalk+Scroll.swift
//  BelloHubUITests
//

import XCTest

/// What a screen shows further up and down: one picture and one tree per position, from the top to the end, each
/// overlapping the one before, as `long/<code>/<number>.png` and `.tree.json`, and `scroll.json`. stitch.py makes one
/// long picture of them.
///
/// It only drags in the right margin, with a stop at the end, so nothing is tapped and nothing runs on; it never pulls
/// a screen that is at its top (that refreshes a list and closes a sheet), and leaves the screen where it found it.
extension PrototypeWalk {
    /// `scroll.json`: where the content shows, how far down the walk's own picture is, and how many positions there
    /// are. Position 0 is that picture itself when it was taken at the top.
    private struct Record: Encodable {
        let frame: [Int]
        let start: Int
        let count: Int
    }

    private static var part: CGFloat { 0.64 }
    private static var most: Int { 60 }

    func saveScroll(_ code: String, _ tree: [PrototypeNode]) {
        guard let scroll = PrototypeScroll(in: tree) else { return }
        let step = scroll.frame.height * Self.part
        var here = tree
        let start = climb(scroll, &here)
        var down = 0, count = 1
        if start > 0 { store(code, 0, here) }
        while count < Self.most {
            drag(step, in: scroll)
            let next = settled()
            let moved = scroll.shift(from: here, to: next)
            guard moved > 0 else { break }
            guard abs((PrototypeScroll(in: next) ?? scroll).frame.minY - scroll.frame.minY) < 4 else {
                miss("\(code): what scrolls moved as a whole")
                break
            }
            here = next
            down += moved
            store(code, count, next)
            count += 1
            if PrototypeScroll(in: next)?.progress ?? 0 >= 100 { break }
        }
        back(down - start, scroll, &here)
        if count == 1, start == 0 { return }
        let frame = [scroll.frame.minX, scroll.frame.minY, scroll.frame.width, scroll.frame.height].map(Int.init)
        let record = Record(frame: frame, start: start, count: count)
        guard let data = try? JSONEncoder().encode(record), let folder = longFolder(code) else { return }
        try? data.write(to: folder.appendingPathComponent("scroll.json"))
    }

    // MARK: - Private

    /// Scrolls up to the top when the walk's picture was taken further down; how far that was.
    private func climb(_ scroll: PrototypeScroll, _ here: inout [PrototypeNode]) -> Int {
        var total = 0
        var place = scroll.progress
        for _ in 0..<Self.most where place != 0 {
            // With no bar to say it is at the top, only a short pull, too short to refresh anything.
            drag(place == nil && total == 0 ? -90 : -scroll.frame.height * Self.part, in: scroll)
            let next = settled()
            let moved = -scroll.shift(from: here, to: next)
            guard moved > 0 else { break }
            here = next
            total += moved
            place = PrototypeScroll(in: next)?.progress
        }
        return total
    }

    /// Back to where the walk was, `distance` points up (or down, when it is negative).
    private func back(_ distance: Int, _ scroll: PrototypeScroll, _ here: inout [PrototypeNode]) {
        var left = distance
        for _ in 0..<Self.most where abs(left) > 3 {
            let limit = scroll.frame.height - 2 * Self.margin - 12
            drag(-max(-limit, min(limit, CGFloat(left))), in: scroll)
            guard let next = tree() else { break }
            let moved = -scroll.shift(from: here, to: next)
            guard moved != 0 else { break }
            here = next
            left -= moved
        }
        if abs(left) > 3 { miss("the screen did not scroll back: \(left) points left") }
    }

    private static var margin: CGFloat { 22 }
    /// A drag this long is needed before the content starts to follow the finger.
    private static var slack: CGFloat { 10 }

    /// Moves the content up by about `distance` (down when it is negative).
    private func drag(_ distance: CGFloat, in scroll: PrototypeScroll) {
        let area = scroll.frame.insetBy(dx: 0, dy: Self.margin)
        let sign: CGFloat = distance < 0 ? -1 : 1
        let length = min(abs(distance) + Self.slack, area.height)
        let from = sign > 0 ? area.maxY : area.minY
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let start = origin.withOffset(CGVector(dx: area.maxX - 12, dy: from))
        let end = origin.withOffset(CGVector(dx: area.maxX - 12, dy: from - sign * length))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0.3)
    }

    /// The tree once the scroll bar has faded and nothing moves.
    private func settled() -> [PrototypeNode] {
        RunLoop.current.run(until: Date().addingTimeInterval(0.8))
        waitForStill()
        return tree() ?? []
    }

    private func store(_ code: String, _ number: Int, _ tree: [PrototypeNode]) {
        guard let folder = longFolder(code) else { return }
        do {
            try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(number).png"))
            try JSONEncoder().encode(tree).write(to: folder.appendingPathComponent("\(number).tree.json"))
        } catch {
            miss("\(code): \(error.localizedDescription)")
        }
    }

    private func longFolder(_ code: String) -> URL? {
        let place = folder.appendingPathComponent("long/\(code)", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: place, withIntermediateDirectories: true)
            return place
        } catch {
            miss("\(code): \(error.localizedDescription)")
            return nil
        }
    }
}
