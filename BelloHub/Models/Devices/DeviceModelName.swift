//
//  DeviceModelName.swift
//  BelloHub
//

import Foundation

/// The name she knows for an Apple model identifier ("iPhone16,1" is "iPhone 15 Pro"). Product names are not
/// translated (Apple keeps them in every language). An identifier not in the table reads as its family ("iPhone",
/// "iPad"), never as a code. Pure; the one owner of device names on her device list and the approval sheet (K7 shows
/// the model from the request, never a name looked up in her list: security checklist 4).
enum DeviceModelName {
    private static let names: [String: String] = [
        "iPhone13,1": "iPhone 12 mini", "iPhone13,2": "iPhone 12", "iPhone13,3": "iPhone 12 Pro",
        "iPhone13,4": "iPhone 12 Pro Max", "iPhone14,4": "iPhone 13 mini", "iPhone14,5": "iPhone 13",
        "iPhone14,2": "iPhone 13 Pro", "iPhone14,3": "iPhone 13 Pro Max", "iPhone14,6": "iPhone SE",
        "iPhone14,7": "iPhone 14", "iPhone14,8": "iPhone 14 Plus", "iPhone15,2": "iPhone 14 Pro",
        "iPhone15,3": "iPhone 14 Pro Max", "iPhone15,4": "iPhone 15", "iPhone15,5": "iPhone 15 Plus",
        "iPhone16,1": "iPhone 15 Pro", "iPhone16,2": "iPhone 15 Pro Max", "iPhone17,3": "iPhone 16",
        "iPhone17,4": "iPhone 16 Plus", "iPhone17,1": "iPhone 16 Pro", "iPhone17,2": "iPhone 16 Pro Max",
        "iPhone17,5": "iPhone 16e", "iPhone18,3": "iPhone 17", "iPhone18,1": "iPhone 17 Pro",
        "iPhone18,2": "iPhone 17 Pro Max", "iPhone18,4": "iPhone Air"
    ]

    static func name(for identifier: String?) -> String {
        guard let identifier else { return "iPhone" }
        if let name = names[identifier] { return name }
        if identifier.hasPrefix("iPad") { return "iPad" }
        if identifier.hasPrefix("Mac") { return "Mac" }
        // The simulator reports its architecture.
        return "iPhone"
    }

    /// "iPhone 15 Pro or iPhone 13": her other devices, as K4 names them, in the interface language's list style.
    static func list(_ names: [String], locale: Locale) -> String {
        var unique: [String] = []
        for name in names where !unique.contains(name) { unique.append(name) }
        return unique.formatted(.list(type: .or).locale(locale))
    }
}
