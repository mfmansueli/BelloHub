//
//  PrivacyWhereFacts.swift
//  BelloHub
//

/// "Where your data is" on Privacy and security (MR-F3, D325): facts in plain sentences, not rows that look like
/// settings. Her records: on this iPhone and in her iCloud (or in the iPhone's backup when sync is off), and how the
/// app is locked while the lock is on. The server facts are fixed lines of the screen (docs/06 section 1: her page
/// and her bookings; section 3: the sealed forms until her iPhone collects them). Pure: the catalog keys, in order.
enum PrivacyWhereFacts {
    static func deviceKeys(syncOn: Bool, lockOn: Bool, biometry: BiometryKind) -> [String] {
        var keys = [syncOn ? "privacy.where.icloudOn" : "privacy.where.icloudOff"]
        guard lockOn else { return keys }
        switch biometry {
        case .faceID: keys.append("privacy.where.lockedFaceID")
        case .touchID: keys.append("privacy.where.lockedTouchID")
        case .opticID, .passcodeOnly: keys.append("privacy.where.lockedPasscode")
        }
        return keys
    }
}
