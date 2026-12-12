//
//  DeviceModelIdentifier.swift
//  BelloHub
//

import Foundation

/// This device's Apple model identifier ("iPhone16,1"), for her device list (D345). The simulator reports the model it
/// simulates; only the identifier leaves the iPhone, never the name she gave it.
enum DeviceModelIdentifier {
    static var current: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var info = utsname()
        uname(&info)
        let machine = withUnsafeBytes(of: &info.machine) { buffer in
            String(bytes: buffer.prefix { $0 != 0 }, encoding: .utf8)
        }
        return machine.flatMap { $0.isEmpty ? nil : $0 } ?? "arm64"
    }
}
