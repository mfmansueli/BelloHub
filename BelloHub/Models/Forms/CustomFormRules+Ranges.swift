//
//  CustomFormRules+Ranges.swift
//  BelloHub
//

// How her ranges are edited without gaps: stored by their starts, the first at 0, each after the one before.

extension CustomFormRules {
    /// Ranges are valid when there is at least one, the first starts at 0 and each starts after the one before. Stored
    /// by starts, they can never leave a gap; the last is "or more".
    static func rangesAreValid(_ ranges: [FormRange]) -> Bool {
        guard let first = ranges.first, first.start == 0, ranges.count <= maxRanges else { return false }
        return zip(ranges, ranges.dropFirst()).allSatisfy { $0.start < $1.start }
    }

    /// "+ Add range": a new last range, starting halfway between the last start and the most the answers can reach
    /// today (at least one point after the last start).
    static func addingRange(to ranges: [FormRange], maxPoints: Int) -> [FormRange] {
        guard ranges.count < maxRanges else { return ranges }
        let lastStart = ranges.last?.start ?? -1
        guard lastStart >= 0 else { return [FormRange(start: 0)] }
        let room = maxPoints - lastStart
        let step = room > 1 ? (room + 1) / 2 : 1
        return ranges + [FormRange(start: lastStart + step)]
    }

    /// Moves where a range starts by `delta` points. The first range always starts at 0, and a start stays after the
    /// one before and before the one after, so ranges never overlap or leave a gap. Out of bounds returns `ranges`.
    static func movingStart(ofRangeAt index: Int, by delta: Int, in ranges: [FormRange]) -> [FormRange] {
        guard index > 0, ranges.indices.contains(index) else { return ranges }
        let start = ranges[index].start + delta
        let afterPrevious = start > ranges[index - 1].start
        let beforeNext = index + 1 >= ranges.count || start < ranges[index + 1].start
        guard afterPrevious, beforeNext else { return ranges }
        var updated = ranges
        updated[index].start = start
        return updated
    }

    /// Whether a start can move by `delta` (the stepper's `-` and `+`).
    static func canMoveStart(ofRangeAt index: Int, by delta: Int, in ranges: [FormRange]) -> Bool {
        movingStart(ofRangeAt: index, by: delta, in: ranges) != ranges
    }

    /// The start that moves when she makes a range longer or shorter: its own, and for the first one, which always
    /// starts at 0, the next one's.
    static func movableStart(ofRangeAt index: Int) -> Int { max(index, 1) }

    /// Deletes a range; the one that becomes first starts at 0, so the points it covered go to its neighbour. The
    /// last range left stays.
    static func removingRange(at index: Int, from ranges: [FormRange]) -> [FormRange] {
        guard ranges.count > 1, ranges.indices.contains(index) else { return ranges }
        var updated = ranges
        updated.remove(at: index)
        updated[0].start = 0
        return updated
    }
}
