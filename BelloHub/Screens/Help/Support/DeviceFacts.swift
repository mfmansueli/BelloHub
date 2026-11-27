//
//  DeviceFacts.swift
//  BelloHub
//

import Foundation

/// The app version, the iPhone model and the iOS version for a support e-mail (wave 5 AX-S). No identifier of her or
/// of the device: the model is the hardware family ("iPhone16,1"), the same for every iPhone of that kind.
struct DeviceFacts: Equatable, Sendable {
    let appVersion: String
    let model: String
    let systemVersion: String

    /// This iPhone and this build. The Simulator reports the model it simulates.
    static var current: DeviceFacts {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "?"
        let build = info["CFBundleVersion"] as? String ?? "?"
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let systemVersion = system.patchVersion == 0
            ? "\(system.majorVersion).\(system.minorVersion)"
            : "\(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"
        return DeviceFacts(appVersion: "\(version) (\(build))", model: modelIdentifier, systemVersion: systemVersion)
    }

    private static var modelIdentifier: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var system = utsname()
        uname(&system)
        let bytes = Mirror(reflecting: system.machine).children.compactMap { $0.value as? Int8 }
        let characters = bytes.prefix { $0 != 0 }.map { Character(UnicodeScalar(UInt8(bitPattern: $0))) }
        return characters.isEmpty ? "iPhone" : String(characters)
    }
}
