//
//  VaultDevice.swift
//  BelloHub
//

import Foundation

/// This install's id, made once and kept in `UserDefaults` (`DefaultsKey.vaultDeviceID`): which device saved a
/// version of a record (D209). A random id with nothing about her or the device in it; a reinstall is a new device.
enum VaultDevice {
    static func id(in defaults: UserDefaults = .standard) -> String {
        if let known = defaults.string(forKey: DefaultsKey.vaultDeviceID) { return known }
        let made = UUID().uuidString
        defaults.set(made, forKey: DefaultsKey.vaultDeviceID)
        return made
    }
}
