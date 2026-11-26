//
//  ToastService.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The app's one toast: what she just did, said once, at the top of the screen, and to VoiceOver
/// (docs/plans/toasts.md, D76). Created in `RootView` and shared with `.environment`, so every sheet and cover sees
/// the same one. Only view models and views raise toasts, never services: a toast answers her own action.
///
/// One at a time, no queue: a queue would make an Undo undo something older than she thinks (section 1.7). The
/// service keeps a stack of hosts (`ToastHost`), and only the topmost one on screen draws the pill, so a toast is
/// never drawn half under a sheet or twice.
///
/// It needs no protocol: it is the app's own state, not an external resource. What it reaches outside (the
/// VoiceOver announcement, the assistive-technology state, the timers) is injected, so tests pass recorders.
@MainActor @Observable
final class ToastService {
    /// A haptic for the host to play once; a new id plays it again.
    struct HapticCue: Equatable {
        let id: UUID
        let haptic: FeedbackHaptic
    }

    private struct Host {
        let id: UUID
        let isPresentation: Bool
    }

    /// The toast on screen, drawn by `topHost`.
    private(set) var current: Toast?
    /// The haptic of the latest result (a toast or an announcement that asked for one).
    private(set) var hapticCue: HapticCue?

    private var hosts: [Host] = []
    private var onReturn: (toast: Toast, host: UUID)?
    private var waitingResult: Toast?
    private var isFocused = false
    private var lifetimeTimer: UUID?
    private var onReturnTimer: UUID?

    private let scheduler: any ToastScheduling
    private let announcer: @MainActor (String) -> Void
    private let context: @MainActor () -> ToastTiming.Context

    /// - Parameters:
    ///   - announcer: says a sentence to VoiceOver; the live one posts a high-priority announcement.
    ///   - context: whether VoiceOver or Switch Control runs, and the UI-test hold, read at each toast.
    init(
        scheduler: any ToastScheduling = TaskToastScheduler(),
        announcer: @escaping @MainActor (String) -> Void = ToastService.postAnnouncement,
        context: @escaping @MainActor () -> ToastTiming.Context = { ToastService.systemContext() }
    ) {
        self.scheduler = scheduler
        self.announcer = announcer
        self.context = context
    }

    /// The app's service. `holdsForUITests` is `-uiToastHold` (DEBUG), read by `RootView`.
    static func live(holdsForUITests: Bool = false) -> ToastService {
        ToastService(context: { ToastService.systemContext(holdsForUITests: holdsForUITests) })
    }

    // MARK: - Showing

    /// The answer to what she just did. It takes the place of whatever is up (that toast's button is gone, which is
    /// safe because no button is the only way to do what it offers).
    func show(
        _ message: String, kind: ToastKind = .done, feedback: FeedbackKind? = nil, action: ToastAction? = nil
    ) {
        onReturn = nil
        cancel(&onReturnTimer)
        present(Toast(message: message, kind: kind, feedback: feedback, action: action))
    }

    /// The same as `show`, after the sheet or cover in front closes, so the pill lands on the screen beneath instead
    /// of sliding away with the sheet. If nothing closes within `ToastTiming.onReturnGiveUp`, it shows where it is.
    func showOnReturn(
        _ message: String, kind: ToastKind = .done, feedback: FeedbackKind? = nil, action: ToastAction? = nil
    ) {
        let toast = Toast(message: message, kind: kind, feedback: feedback, action: action)
        guard let front = hosts.last, front.isPresentation else {
            show(message, kind: kind, feedback: feedback, action: action)
            return
        }
        onReturn = (toast, front.id)
        cancel(&onReturnTimer)
        onReturnTimer = scheduler.schedule(after: ToastTiming.onReturnGiveUp) { [weak self] in
            self?.deliverOnReturn()
        }
    }

    /// What came of work that took a while (an export, an import). It never takes the place of a toast with a button
    /// or of other work still under way: it waits until that one goes. Only the newest waiting result is kept.
    func showResult(
        _ message: String, kind: ToastKind = .done, feedback: FeedbackKind? = nil, action: ToastAction? = nil
    ) {
        let toast = Toast(message: message, kind: kind, feedback: feedback, action: action)
        if let current, current.action != nil || current.kind == .working {
            waitingResult = toast
        } else {
            present(toast)
        }
    }

    /// A pill with the system spinner while work runs. Its result takes its place with `finish`.
    @discardableResult
    func showWorking(_ message: String) -> Toast.ID {
        let toast = Toast(message: message, kind: .working)
        onReturn = nil
        cancel(&onReturnTimer)
        present(toast)
        return toast.id
    }

    /// Turns the working pill into its result: same pill, new icon and words, the result's haptic. If another
    /// toast took its place meanwhile, the result waits its turn (`showResult`): an older work never ends a newer one.
    func finish(
        _ work: Toast.ID, with message: String, kind: ToastKind = .done, feedback: FeedbackKind? = nil,
        action: ToastAction? = nil
    ) {
        guard current?.id == work else {
            showResult(message, kind: kind, feedback: feedback, action: action)
            return
        }
        present(Toast(id: work, message: message, kind: kind, feedback: feedback, action: action))
    }

    /// Lets the working pill go when there is nothing to say.
    func endWorking(_ work: Toast.ID) {
        guard current?.id == work else { return }
        dismiss()
    }

    /// A VoiceOver-only result, for a change the screen already shows in place (a "Copied" label, a row that changes
    /// state). No pill; with `haptic` the success haptic plays too.
    func announce(_ message: String, haptic: Bool = false) {
        announcer(message)
        if haptic { hapticCue = HapticCue(id: UUID(), haptic: .success) }
    }

    // MARK: - Leaving

    /// She dismissed it (a tap on the words, a swipe up, the VoiceOver escape), its button ran, or its time ended.
    /// A result that was waiting behind it comes next.
    func dismiss() {
        current = nil
        isFocused = false
        cancel(&lifetimeTimer)
        if let next = waitingResult {
            waitingResult = nil
            present(next)
        }
    }

    /// Runs the button of the toast on screen, then dismisses it.
    func performAction() {
        guard let action = current?.action else { return }
        dismiss()
        action.perform()
    }

    /// Drops the toast, the waiting result and every button closure: the app went to the background, locked or
    /// signed out, so nothing appears minutes later over another screen and no Undo outlives its context.
    func clear() {
        current = nil
        waitingResult = nil
        onReturn = nil
        isFocused = false
        cancel(&lifetimeTimer)
        cancel(&onReturnTimer)
    }

    /// VoiceOver focus moved onto the toast or away from it. On it, the time stops; off it, the toast gets its whole
    /// time again, so she can hear it and reach its button.
    func accessibilityFocusChanged(isFocused focused: Bool) {
        guard current != nil, focused != isFocused else { return }
        isFocused = focused
        if focused {
            cancel(&lifetimeTimer)
        } else if let current {
            scheduleLifetime(of: current)
        }
    }

    // MARK: - Hosts (ToastHost only)

    /// The host drawing the pill: the last one on screen.
    var topHost: UUID? { hosts.last?.id }

    func hostAppeared(_ id: UUID, isPresentation: Bool = false) {
        hosts.removeAll { $0.id == id }
        hosts.append(Host(id: id, isPresentation: isPresentation))
    }

    func hostDisappeared(_ id: UUID) {
        hosts.removeAll { $0.id == id }
        if onReturn?.host == id { deliverOnReturn() }
    }

    // MARK: - Private

    private func deliverOnReturn() {
        cancel(&onReturnTimer)
        guard let pending = onReturn else { return }
        onReturn = nil
        present(pending.toast)
    }

    private func present(_ toast: Toast) {
        if let current, current.id != toast.id, current.saysTheSame(as: toast) {
            // The same words again while they are up: only the time starts over (no new pill, no second haptic).
            self.current?.action = toast.action
            scheduleLifetime(of: current)
            return
        }
        current = toast
        isFocused = false
        if let feedback = toast.feedback { hapticCue = HapticCue(id: UUID(), haptic: feedback.haptic) }
        announcer(toast.announcement())
        scheduleLifetime(of: toast)
    }

    private func scheduleLifetime(of toast: Toast) {
        cancel(&lifetimeTimer)
        let lifetime = ToastTiming.lifetime(
            kind: toast.kind, hasAction: toast.action != nil, message: toast.message, context: context()
        )
        guard case .seconds(let seconds) = lifetime else { return }
        let id = toast.id
        lifetimeTimer = scheduler.schedule(after: seconds) { [weak self] in
            guard let self, self.current?.id == id else { return }
            self.dismiss()
        }
    }

    private func cancel(_ token: inout UUID?) {
        if let token { scheduler.cancel(token) }
        token = nil
    }

    // MARK: - System

    /// A high-priority announcement, so a focus move after a sheet closes does not cut it off.
    static func postAnnouncement(_ message: String) {
        var text = AttributedString(message)
        text.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(text).post()
    }

    static func systemContext(holdsForUITests: Bool = false) -> ToastTiming.Context {
        ToastTiming.Context(
            voiceOverRunning: UIAccessibility.isVoiceOverRunning,
            switchControlRunning: UIAccessibility.isSwitchControlRunning,
            holdsForUITests: holdsForUITests
        )
    }
}
