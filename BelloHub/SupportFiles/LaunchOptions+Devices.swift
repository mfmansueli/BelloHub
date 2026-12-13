//
//  LaunchOptions+Devices.swift
//  BelloHub
//

extension LaunchOptions {
    /// The launch hooks of devices and keys (multi-device step 6), DEBUG only like every launch option. One simulator
    /// plays one device; `UITestDeviceApprovalRepository` plays the other with the real cryptography.
    struct DeviceHooks: Equatable {
        /// `-uiDevices <scenario>`: `newDevice` (this iPhone has no key; the other device joins and approves),
        /// `newDeviceRefused`, `newDeviceExpired`, `approver` (a new device asks this one), `approverMismatch`
        /// (the new device reveals a key it did not commit to), `devices` (three devices on the list).
        var scenario: String?
        /// `-uiRecoveryKey decline`: the system's Passwords save fails. Any value also lets K11 offer itself after the
        /// setup, which other UI tests that walk the setup never see.
        var recoveryKey: String?

        init() {}

        init(arguments: [String]) {
            scenario = Self.value(after: "-uiDevices", in: arguments)
            recoveryKey = Self.value(after: "-uiRecoveryKey", in: arguments)
        }

        /// This iPhone starts without a key (K4).
        var startsWithoutKey: Bool { scenario?.hasPrefix("newDevice") == true }

        private static func value(after flag: String, in arguments: [String]) -> String? {
            guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }
    }
}
