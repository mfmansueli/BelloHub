//
//  ReorderStep.swift
//  BelloHub
//

import SwiftUI

/// One step of a reorder without dragging: Move up, Move down, Move to top (WCAG 2.5.7). Dragging a row by its grip
/// is impossible with tremor, Dwell, Switch Control and most Voice Control use, so every reorderable list offers these
/// steps too (`ReorderActions`). The rule is pure: it turns a step into the `source` and `destination` of SwiftUI's
/// `onMove` contract, so each list keeps its one move function and its one owner of the order.
enum ReorderStep: CaseIterable, Hashable {
    case up
    case down
    case toTop

    /// The `onMove` destination for the row at `index` of `count` rows, or nil when the step does nothing there: up
    /// and to top at the first row, down at the last. To top starts at the third row; on the second it would only
    /// repeat Move up.
    func destination(from index: Int, count: Int) -> Int? {
        guard count > 1, (0..<count).contains(index) else { return nil }
        switch self {
        case .up: return index > 0 ? index - 1 : nil
        // `onMove` inserts before the element that was at `destination`, so one place down is two indices on.
        case .down: return index < count - 1 ? index + 2 : nil
        case .toTop: return index > 1 ? 0 : nil
        }
    }

    /// The steps that move the row: the named accessibility actions (VoiceOver, Switch Control, Voice Control).
    static func available(at index: Int, count: Int) -> [ReorderStep] {
        allCases.filter { $0.destination(from: index, count: count) != nil }
    }

    /// The steps a row's menu lists, the ones that do nothing there disabled, so the menu keeps its shape from row to
    /// row: none for a single row, no Move to top in a list of two.
    static func menuSteps(count: Int) -> [ReorderStep] {
        switch count {
        case ..<2: []
        case 2: [.up, .down]
        default: allCases
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .up: LocalizedStringResource("reorder.moveUp", defaultValue: "Move up")
        case .down: LocalizedStringResource("reorder.moveDown", defaultValue: "Move down")
        case .toTop: LocalizedStringResource("reorder.moveToTop", defaultValue: "Move to top")
        }
    }

    /// The menu button's identifier, the same in every row ("reorder.moveDown"): UI tests open one row's menu at a time.
    var identifier: String {
        switch self {
        case .up: "reorder.moveUp"
        case .down: "reorder.moveDown"
        case .toTop: "reorder.moveToTop"
        }
    }

    var icon: Icon {
        switch self {
        case .up: .moveUp
        case .down: .moveDown
        case .toTop: .moveToTop
        }
    }
}
