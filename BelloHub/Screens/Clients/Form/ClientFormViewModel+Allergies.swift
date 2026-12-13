//
//  ClientFormViewModel+Allergies.swift
//  BelloHub
//

import Foundation

extension ClientFormViewModel {
    /// AL-02 (D301): an allergy tapped (or typed) on the new-client form joins her draft; tapped again, it leaves.
    func toggleAllergy(_ name: String) {
        if let same = OptionNameRules.match(name, in: draft.allergies) {
            draft.allergies.removeAll { $0 == same }
        } else {
            draft.allergies.append(name)
        }
    }
}
