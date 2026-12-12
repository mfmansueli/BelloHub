//
//  OnboardingProgressStore.swift
//  BelloHub
//

import Foundation
import os

/// Keeps one user's unfinished setup (`OnboardingProgress`, JSON) in `UserDefaults` under
/// `DefaultsKey.onboardingProgress.<userID>`, so the setup resumes after a relaunch. Cleared when the setup is saved.
@MainActor
final class OnboardingProgressStore {
    private let defaults: UserDefaults
    private let key: String
    private let logger = Logger(subsystem: "app.bellohub", category: "setup")

    init(defaults: UserDefaults, userID: String) {
        self.defaults = defaults
        key = DefaultsKey.onboardingProgress + "." + userID
    }

    /// The saved progress, or nil when there is none or it was written by an older version that no longer reads.
    func load() -> OnboardingProgress? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(OnboardingProgress.self, from: data)
    }

    /// A failed encode keeps the previous save, so a relaunch resumes from an older step; it shows nothing on the
    /// screen (the setup still works in memory) but leaves a line in the device log for a problem report (TS43-E05).
    func save(_ progress: OnboardingProgress) {
        do {
            defaults.set(try JSONEncoder().encode(progress), forKey: key)
        } catch {
            logger.error("Setup progress not saved: \(String(describing: type(of: error)), privacy: .public)")
        }
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
