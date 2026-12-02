//
//  PrototypeNode.swift
//  BelloHubUITests
//

import XCTest

/// One element of the screen behind a picture of the prototype, as design/prototype/app/hotspots.py reads it. The whole
/// tree is kept, flat and in drawing order (`depth` gives the nesting back): what can be tapped is worked out there, so
/// a better rule never needs the walk again.
struct PrototypeNode: Encodable {
    let type: UInt
    let identifier: String
    let label: String
    let frame: [Int]
    let depth: Int
    let isEnabled: Bool
    let isSelected: Bool
    let value: String

    private enum CodingKeys: String, CodingKey {
        case type = "t", identifier = "i", label = "l", frame = "f", depth = "d", isEnabled = "e", isSelected = "s"
        case value = "v"
    }

    /// The element and everything inside it.
    @MainActor
    static func all(in snapshot: XCUIElementSnapshot, depth: Int = 0) -> [PrototypeNode] {
        let node = PrototypeNode(
            type: snapshot.elementType.rawValue, identifier: snapshot.identifier, label: snapshot.label,
            frame: points(snapshot.frame), depth: depth, isEnabled: snapshot.isEnabled, isSelected: snapshot.isSelected,
            value: snapshot.value as? String ?? ""
        )
        return [node] + snapshot.children.flatMap { all(in: $0, depth: depth + 1) }
    }

    /// A frame in whole points; an element with no place on the screen has an infinite one.
    static func points(_ frame: CGRect) -> [Int] {
        guard !frame.isNull, !frame.isInfinite else { return [0, 0, 0, 0] }
        return [frame.minX, frame.minY, frame.width, frame.height].map {
            $0.isFinite ? Int(max(-100_000, min(100_000, $0)).rounded()) : 0
        }
    }
}
