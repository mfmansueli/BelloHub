//
//  ServiceDuplicateRules.swift
//  BelloHub
//

import Foundation

/// "Same service twice" (D211): services on her list more than once under one name, from setups run on two iPhones
/// before D207. The copy that stays is the first switched-on one in her order (the one her booking page lists first),
/// so its price and time are what she already shows.
enum ServiceDuplicateRules {
    static func groups(in services: [Service]) -> [DuplicateGroup<Service>] {
        let ordered = ServiceRules.ordered(services)
        var byKey: [String: [Service]] = [:]
        var keys: [String] = []
        for service in ordered {
            let key = NameFold.key(service)
            if byKey[key] == nil { keys.append(key) }
            byKey[key, default: []].append(service)
        }
        return keys.compactMap { key in
            guard let copies = byKey[key], copies.count > 1 else { return nil }
            let kept = copies.first(where: \.isActive) ?? copies[0]
            return DuplicateGroup(kept: kept, extras: copies.filter { $0.id != kept.id })
        }
    }
}
