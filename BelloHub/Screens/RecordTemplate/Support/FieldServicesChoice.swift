//
//  FieldServicesChoice.swift
//  BelloHub
//

import Foundation

/// Which services ask a visit field, as the switches of "Aparece em" hold it (board 8Q). Stored as before: an empty
/// list means every service, so a service she creates later asks the field too.
struct FieldServicesChoice: Equatable, Sendable {
    let services: [UUID]
    private(set) var on: Set<UUID>

    init(services: [UUID], selected: [UUID]) {
        self.services = services
        let known = selected.filter(services.contains)
        on = Set(known.isEmpty ? services : known)
    }

    var isEvery: Bool { on.count == services.count }

    /// No service at all would hide the field everywhere, which is what switching it off is for.
    var isValid: Bool { !on.isEmpty }

    func isOn(_ id: UUID) -> Bool { on.contains(id) }

    mutating func set(_ id: UUID, on isOn: Bool) {
        guard services.contains(id) else { return }
        if isOn { on.insert(id) } else { on.remove(id) }
    }

    mutating func setEvery(_ isOn: Bool) {
        on = isOn ? Set(services) : []
    }

    /// What the field keeps, in the order of her services.
    var stored: [UUID] { isEvery ? [] : services.filter(on.contains) }
}
