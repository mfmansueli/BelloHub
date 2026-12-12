//
//  PrivacyViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Privacy and security (7.7): the lock switch and its grace and the legal texts to read. Names in
/// the calendar are only shown here (their home is iPhone Calendar, R11).
@MainActor
@Observable
final class PrivacyViewModel {
    private(set) var openedNotice: LegalNoticeText?
    private(set) var legalErrorMessage: String?
    /// The legal text that did not open, so the notice's Try again opens the same one (D125: an action line).
    private(set) var failedLegalNotice: LegalNotice?
    private(set) var lockEnabled: Bool
    private(set) var graceSeconds: Int

    private let lock: AppLockService
    private let notifications: NotificationSettingsService
    private let legal: any LegalNoticeLibrary
    let localization: AppLocalization

    init(
        lock: AppLockService, notifications: NotificationSettingsService,
        legal: any LegalNoticeLibrary = BundleLegalNoticeLibrary(), localization: AppLocalization
    ) {
        self.lock = lock
        self.notifications = notifications
        self.legal = legal
        self.localization = localization
        lockEnabled = lock.isEnabled
        graceSeconds = lock.graceSeconds
    }

    // MARK: - Reading

    var biometryKind: BiometryKind { lock.biometryKind }
    /// Her events in the iPhone's calendar say "Bello Hub appointment" (iPhone Calendar keeps the switch).
    var hidesNames: Bool { notifications.hideNamesOnLockScreen }
    var graceOptions: [Int] { LockPolicy.graceOptions }

    // MARK: - Lock

    func setLockEnabled(_ value: Bool) {
        lock.setEnabled(value)
        lockEnabled = lock.isEnabled
    }

    func setGraceSeconds(_ seconds: Int) {
        lock.setGraceSeconds(seconds)
        graceSeconds = lock.graceSeconds
    }

    // MARK: - Legal

    func open(_ notice: LegalNotice) {
        do {
            openedNotice = try legal.latest(notice, localization: localization)
            legalErrorMessage = nil
            failedLegalNotice = nil
        } catch {
            failedLegalNotice = notice
            legalErrorMessage = String(interface: LocalizedStringResource(
                "privacy.legal.error", defaultValue: "This text could not be opened right now."
            ))
        }
    }

    /// Opens again the legal text that did not open.
    func retryLegal() {
        if let failedLegalNotice { open(failedLegalNotice) }
    }

    func closeNotice() {
        openedNotice = nil
    }
}
