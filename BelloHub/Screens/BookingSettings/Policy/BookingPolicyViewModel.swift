//
//  BookingPolicyViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Cancellations and no-shows (MR-P1 to P3, D285): the free window, rescheduling, what clients may
/// do after it, the reminder, late arrivals and the no-show protection, with the text clients read built from them by
/// `PolicyRuleText`. One screen since the two shared the free window and linked to each other. Every change is saved as
/// she makes it, through the `BookingSetupEditor` the booking page shares.
@MainActor
@Observable
final class BookingPolicyViewModel {
    static let graceOptions = [5, 10, 15, 20]
    /// How many times a visit may be moved, in menu order; nil is "no limit".
    static let rescheduleOptions: [Int?] = [1, 2, 3, nil]

    let editor: BookingSetupEditor
    private let ruleText: PolicyRuleText
    /// The app's toasts: a failed save says so with Try again. Nil in previews and older tests (the notice stays).
    private let toasts: ToastService?

    init(
        editor: BookingSetupEditor, localization: AppLocalization, professionalName: String,
        toasts: ToastService? = nil
    ) {
        self.editor = editor
        self.toasts = toasts
        ruleText = PolicyRuleText(localization: localization, professionalName: professionalName)
    }

    // MARK: - Reading

    var cancellation: CancellationPolicy { editor.setup.cancellation }
    var noShow: NoShowPolicy { editor.setup.noShow }

    /// Every sentence clients read, cancellation and no-shows together, as the page shows them (MR-P3).
    var ruleLines: [String] {
        ruleText.lines(cancellation: cancellation, noShow: noShow)
    }

    /// The free-window sentence, quoted by the live line under "Free changes".
    var freeWindowLine: String { ruleText.freeWindow(cancellation.freeWindowHours) }

    var errorMessage: String? { editor.saveErrorMessage }

    // MARK: - Cancellations

    func appear() {
        editor.adoptStored()
    }

    func setFreeWindow(_ hours: Int) {
        change { $0.cancellation.freeWindowHours = hours }
    }

    func setClientCanReschedule(_ value: Bool) {
        change { $0.cancellation.clientCanReschedule = value }
    }

    func setMaxReschedules(_ value: Int?) {
        change { $0.cancellation.maxReschedules = value }
    }

    func setAfterWindowCancel(_ value: AfterWindowCancel) {
        change { $0.cancellation.afterWindowCancel = value }
    }

    func setAfterWindowReschedule(_ value: AfterWindowReschedule) {
        change { $0.cancellation.afterWindowReschedule = value }
    }

    func setAskConfirmation(_ value: Bool) {
        change { $0.cancellation.askConfirmation = value }
    }

    func setGraceMinutes(_ minutes: Int) {
        change { $0.cancellation.graceMinutes = minutes }
    }

    // MARK: - No-shows

    func setProtection(_ value: Bool) {
        change { $0.noShow.isOn = value }
    }

    /// The limit, kept inside 1 to 5.
    func setLimit(_ value: Int) {
        let limit = min(max(value, NoShowPolicy.limitRange.lowerBound), NoShowPolicy.limitRange.upperBound)
        change { $0.noShow.limit = limit }
    }

    func setAction(_ value: NoShowAction) {
        change { $0.noShow.action = value }
    }

    func setLateCancelCounts(_ value: Bool) {
        change { $0.noShow.lateCancelCounts = value }
    }

    func setCountingMonths(_ months: Int) {
        change { $0.noShow.countingMonths = months }
    }

    func dismissError() {
        editor.dismissSaveError()
    }

    // MARK: - Private

    /// Fire-and-forget for a switch or a menu; the editor shows the change at once.
    private func change(_ edit: @escaping (inout BookingSetup) -> Void) {
        editor.change(edit, toasts: toasts)
    }
}
