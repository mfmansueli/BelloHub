//
//  PublishedHere.swift
//  BelloHub
//

import Foundation

/// What this device knows of its own part in her page (D205), per user: when it last published (the server's time) and
/// the address she saved here that the server has not taken yet. Device-only by nature: it is about this device.
struct PublishedHere {
    let defaults: UserDefaults

    func date(userID: String) -> Date? {
        (defaults.dictionary(forKey: DefaultsKey.publishingPublishedAt) as? [String: Date])?[userID]
    }

    func setDate(_ date: Date, userID: String) {
        var all = (defaults.dictionary(forKey: DefaultsKey.publishingPublishedAt) as? [String: Date]) ?? [:]
        all[userID] = date
        defaults.set(all, forKey: DefaultsKey.publishingPublishedAt)
    }

    func chosenAddress(userID: String) -> String? {
        (defaults.dictionary(forKey: DefaultsKey.publishingChosenSlug) as? [String: String])?[userID]
    }

    func setChosenAddress(_ slug: String?, userID: String) {
        var all = (defaults.dictionary(forKey: DefaultsKey.publishingChosenSlug) as? [String: String]) ?? [:]
        all[userID] = slug
        defaults.set(all, forKey: DefaultsKey.publishingChosenSlug)
    }

    func forget(userID: String) {
        for key in [DefaultsKey.publishingPublishedAt, DefaultsKey.publishingChosenSlug] {
            var all = defaults.dictionary(forKey: key) ?? [:]
            all[userID] = nil
            defaults.set(all, forKey: key)
        }
    }
}
