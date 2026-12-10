//
//  TagDuplicateRules.swift
//  BelloHub
//

import Foundation

/// "Same tag twice" (D211): tags on her list more than once under one name. The first in her order stays, with its
/// color.
enum TagDuplicateRules {
    static func groups(in tags: [Tag]) -> [DuplicateGroup<Tag>] {
        var byKey: [String: [Tag]] = [:]
        var keys: [String] = []
        for tag in Tag.ordered(tags) {
            let key = NameFold.key(tag.name)
            if byKey[key] == nil { keys.append(key) }
            byKey[key, default: []].append(tag)
        }
        return keys.compactMap { key in
            guard let copies = byKey[key], copies.count > 1 else { return nil }
            return DuplicateGroup(kept: copies[0], extras: Array(copies.dropFirst()))
        }
    }
}
