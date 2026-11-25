//
//  PrivacySummary.swift
//  BelloHub
//

import Foundation

/// The lines Privacy and security (7.7) derives: the lock-after label of each grace option. Pure.
enum PrivacySummary {
    /// The catalog key for a grace option: "Immediately", "After 30 seconds", ...
    static func graceKey(_ seconds: Int) -> String {
        switch seconds {
        case 0: "privacy.lockAfter.immediately"
        case 30: "privacy.lockAfter.30s"
        case 60: "privacy.lockAfter.1m"
        case 300: "privacy.lockAfter.5m"
        case 900: "privacy.lockAfter.15m"
        default: "privacy.lockAfter.1m"
        }
    }
}
