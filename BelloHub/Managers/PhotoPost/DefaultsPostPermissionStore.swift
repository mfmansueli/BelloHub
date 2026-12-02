//
//  DefaultsPostPermissionStore.swift
//  BelloHub
//

import Foundation

/// The tick in `UserDefaults` (`DefaultsKey.photoPostPermission`): a yes or no, nothing about any client.
/// `@unchecked Sendable` because `UserDefaults` is documented as thread-safe but the SDK does not mark it `Sendable`;
/// remove when it does.
struct DefaultsPostPermissionStore: PostPermissionStoring, @unchecked Sendable {
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func isConfirmed() -> Bool {
        defaults.bool(forKey: DefaultsKey.photoPostPermission)
    }

    func setConfirmed(_ confirmed: Bool) {
        defaults.set(confirmed, forKey: DefaultsKey.photoPostPermission)
    }
}
