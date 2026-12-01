//
//  VisitReturnChoices.swift
//  BelloHub
//

import Foundation

/// The chips of "Come back in" on the visit form (the approved prototype): two, four, six and eight weeks, plus the
/// service's own interval when it is another, in order; "No return" is its own chip. Few enough to be one tap each
/// with gloves on; any other interval she says or types stays as written. Pure.
enum VisitReturnChoices {
    static let usual = [2, 4, 6, 8]

    static func chips(serviceWeeks: Int) -> [Int] {
        guard serviceWeeks > 0, !usual.contains(serviceWeeks) else { return usual }
        return (usual + [serviceWeeks]).sorted()
    }
}
