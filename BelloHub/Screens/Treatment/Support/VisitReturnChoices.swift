//
//  VisitReturnChoices.swift
//  BelloHub
//

import Foundation

/// The weeks of "Come back in" on the visit form (D163, R3): one, two, three, four, six and eight, plus the service's
/// own interval when it is another, in order. Any other interval she says or types stays as written. Pure.
enum VisitReturnChoices {
    static let usual = [1, 2, 3, 4, 6, 8]

    static func weeks(serviceWeeks: Int) -> [Int] {
        guard serviceWeeks > 0, !usual.contains(serviceWeeks) else { return usual }
        return (usual + [serviceWeeks]).sorted()
    }
}
