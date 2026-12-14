//
//  PublishingService.swift
//  BelloHub
//

import Foundation
import Observation

/// Puts her booking page online and keeps it in step with the app: the profile, the services she offers, her hours and
/// days off, buffer, notice and window, the pause and the policies. Read with `@Environment(PublishingService.self)`.
///
/// Rules it keeps:
/// - **She decides.** Nothing is published until she taps "Go online" (`goOnlineAsync()`); after that every change to
///   her page is published by itself, a moment after she stops editing (debounced), one publish at a time (queued),
///   and only when the payload differs from what the server already has (idempotent).
/// - **Honest offline.** A failed publish never pretends. The state says what failed (`PublishFailure`), the page on
///   the server stays as it was, and a retryable failure is tried again by itself after a growing pause, or at once
///   with `retry()`.
/// - **Clinical data never travels.** The payloads come from `PublishPayloads`, which only knows the public page.
/// - **Nothing outlives the session.** `clear()` runs on lock and sign-out; whether she is "online" is kept per user in
///   `UserDefaults` so a relaunch resumes publishing without asking again.
///
/// There is no unpublish function on the server: `stop()` publishes the page as "not taking bookings" (D15's pause,
/// with no return date) and stops publishing changes; `goOnlineAsync()` reverses it.
@MainActor
@Observable
final class PublishingService {
    /// Set only by this type and its extensions (the served page, D205).
    var state: PublishState = .notOnline
    /// When the last publish went through.
    private(set) var lastPublishedAt: Date?
    /// D204: her page is being read from the server at start; until it answers the screens say nothing about it,
    /// never "not online yet" for a page her other iPhone put online.
    private(set) var isConfirmingPage = false
    /// The server account, after the first `ensureAccount` of this session. Set only by this type's files.
    var account: AccountInfo?
    /// What her page still needs before it first goes online (`GoOnlineMinimums`, D215), read again after every vault
    /// change, for the Home offer and Quick access (D261). Set by this type only.
    var missingMinimums: [GoOnlineMinimums.Item] = []
    /// Why no service can be booked (`GoOnlineMinimums.servicesGap`), read with `missingMinimums`: Home offers Set
    /// prices when values are all that is missing. Set by this type only.
    var servicesGap: GoOnlineMinimums.ServicesGap?
    /// The failed publishes that carried her change (toasts.md S69), read by `PublishFailureToaster`.
    let changeFailures = PublishChangeFailures()

    /// The booking server, shared with the screens that only need the address check.
    @ObservationIgnored let repository: any BookingRepository

    @ObservationIgnored let source: any PublishingSource
    /// Her inbox key generations (form key replacement, one replaced on another iPhone); nil in previews and tests.
    @ObservationIgnored let keys: (any InboxKeyRotating)?
    @ObservationIgnored let defaults: UserDefaults
    @ObservationIgnored let now: @Sendable () -> Date
    @ObservationIgnored let debounce: Duration
    @ObservationIgnored private let retryDelays: [Duration]
    @ObservationIgnored let sleeper: @Sendable (Duration) async throws -> Void
    /// How often her page is read again while the app is open (D205); nil reads it once per session (tests).
    @ObservationIgnored private let followEvery: Duration?
    /// Writes the address the server holds into her booking setup (D205), wired to `BookingSetupService`.
    @ObservationIgnored var adoptAddress: AddressAdopter = { _, _ in }

    // The ones below that are not private are for this type's other files (+FormKey, +ServedPage): set only there.
    @ObservationIgnored private(set) var userID: String?
    @ObservationIgnored var wantsOnline = false
    @ObservationIgnored var isLive = false
    @ObservationIgnored var claimedSlug: String?
    @ObservationIgnored var lastProfile: PublishProfileRequest?
    @ObservationIgnored var lastAvailability: PublishAvailabilityRequest?
    @ObservationIgnored private var attempt = 0
    /// The served inbox key was checked against the derived one since the profile last changed (docs/06 3.2).
    @ObservationIgnored var keyVerified = false
    /// The page serves a key that is not hers: nothing is published until she retries.
    @ObservationIgnored var keyMismatch = false
    /// The served key was compared with her later generations this session (`adoptServedGeneration`).
    @ObservationIgnored var servedGenerationChecked = false
    @ObservationIgnored private var isDirty = false
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    @ObservationIgnored private var debounceTask: Task<Void, Never>?
    @ObservationIgnored private var retryTask: Task<Void, Never>?
    @ObservationIgnored private var listenTask: Task<Void, Never>?
    @ObservationIgnored private var servedPageTask: Task<Void, Never>?
    /// The pending read of `missingMinimums` (`+Minimums`). Set only by this type's files.
    @ObservationIgnored var minimumsTask: Task<Void, Never>?
    /// D201: the key here opens none of her records (`AppLockService`): no publish and no form key replacement.
    @ObservationIgnored var keyOpensNone: @MainActor () -> Bool = { false }

    init(
        repository: any BookingRepository,
        source: any PublishingSource,
        keys: (any InboxKeyRotating)? = nil,
        defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() },
        debounce: Duration = .seconds(2),
        retryDelays: [Duration] = [.seconds(15), .seconds(60), .seconds(300)],
        sleeper: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        followEvery: Duration? = nil
    ) {
        self.followEvery = followEvery
        self.repository = repository
        self.source = source
        self.keys = keys
        self.defaults = defaults
        self.now = now
        self.debounce = debounce
        self.retryDelays = retryDelays.isEmpty ? [.seconds(60)] : retryDelays
        self.sleeper = sleeper
    }

    // MARK: - Lifecycle

    /// Starts watching her vault for `userID` (call when the app opens, unlocked). If she put the page online from this
    /// phone before, the first change signal brings the server up to date; nothing is published for a user who never
    /// went online.
    func start(userID: String) {
        guard self.userID != userID || listenTask == nil else { return }
        clear()
        self.userID = userID
        wantsOnline = defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == userID
        if wantsOnline {
            // The page was online last time: assume it still is until a publish says otherwise.
            isLive = true
            state = .publishing(wasOnline: true)
        } else if wasStopped {
            state = .stopped
        }
        listenTask = Task { [weak self, source] in
            for await _ in source.changes() {
                guard !Task.isCancelled else { return }
                self?.inputsDidChange()
                self?.scheduleMinimumsRead()
            }
        }
        // What her page still misses is read at once, not after the first vault change: until then Home offered the
        // one-tap publish while her prices were missing (H2, final capture 2026-12-13).
        minimumsTask = Task { [weak self] in await self?.readMinimums() }
        // D205: whatever this iPhone chose before, the page the server serves is her page.
        isConfirmingPage = true
        servedPageTask = Task { [weak self, followEvery, sleeper] in
            await self?.followServedPage()
            // A task cancelled by `clear()` leaves the flag to the session that replaced it.
            guard !Task.isCancelled else { return }
            self?.isConfirmingPage = false
            guard let followEvery else { return }
            while !Task.isCancelled {
                try? await sleeper(followEvery)
                guard !Task.isCancelled else { return }
                await self?.followServedPage()
            }
        }
    }

    /// Forgets the session (lock, sign-out): stops every task and empties what was learned. What she chose
    /// (`publishingOnlineUserID`) stays, because locking the app is not stopping her page.
    func clear() {
        listenTask?.cancel()
        debounceTask?.cancel()
        retryTask?.cancel()
        listenTask = nil
        servedPageTask?.cancel()
        servedPageTask = nil
        minimumsTask?.cancel()
        minimumsTask = nil
        missingMinimums = []
        servicesGap = nil
        isConfirmingPage = false
        debounceTask = nil
        retryTask = nil
        syncTask?.cancel()
        syncTask = nil
        source.forget()
        userID = nil
        wantsOnline = false
        isLive = false
        claimedSlug = nil
        lastProfile = nil
        lastAvailability = nil
        attempt = 0
        keyVerified = false
        keyMismatch = false
        servedGenerationChecked = false
        isDirty = false
        changeFailures.reset()
        account = nil
        lastPublishedAt = nil
        state = .notOnline
    }

    // MARK: - Actions

    /// Tries a failed publish again without waiting for the timer.
    func retry() {
        Task { await retryAsync() }
    }

    func retryAsync() async {
        retryTask?.cancel()
        keyMismatch = false
        changeFailures.rearm()
        await syncNow()
    }

    /// Takes the page out of service (at its address, not taking bookings) and stops publishing changes, whatever she
    /// has switched on (BUSINESS-SETUP-02). Returns whether the server accepted it; on a failure she is still online.
    /// No publish starts meanwhile and a running one ends first: landing last, it put the page back online.
    @discardableResult
    func stop() async -> Bool {
        guard userID != nil else { return false }
        wantsOnline = false
        await syncTask?.value
        retryTask?.cancel()
        debounceTask?.cancel()
        if !isLive {
            forgetWanting()
            state = wasStopped ? .stopped : .notOnline
            return true
        }
        state = .publishing(wasOnline: true)
        do {
            let inputs = try await source.inputs(now: now())
            let previous = lastProfile?.profile.services ?? []
            let request = PublishPayloads.offlineProfile(inputs, now: now(), previousServices: previous)
            recordPublished(try await repository.publishProfile(request))
        } catch {
            wantsOnline = defaults.string(forKey: DefaultsKey.publishingOnlineUserID) == userID
            state = .error(Self.failure(for: error), wasOnline: true)
            return false
        }
        forgetWanting()
        if let userID { defaults.set(userID, forKey: DefaultsKey.publishingStoppedUserID) }
        isLive = false
        lastProfile = nil
        lastAvailability = nil
        state = .stopped
        return true
    }

    // MARK: - Changes

    /// A vault change, or one outside it (her reminder hour, `NotificationSettingsService`): publishes a moment later.
    func inputsDidChange() {
        guard wantsOnline else { return }
        debounceTask?.cancel()
        debounceTask = Task { [weak self, debounce, sleeper] in
            try? await sleeper(debounce)
            guard !Task.isCancelled else { return }
            // The publish runs in its own task so a later edit cancelling this timer never cancels a request in flight.
            Task { await self?.syncNow() }
        }
    }

    /// Publishes what changed, after any publish already running. Returns when the page is up to date or has failed.
    func syncNow() async {
        // The first read of her page decides what this iPhone publishes (D205): never its copy over a newer page.
        if isConfirmingPage, let following = servedPageTask { await following.value }
        guard wantsOnline, userID != nil else { return }
        if let running = syncTask {
            isDirty = true
            await running.value
            return
        }
        let task = Task { [weak self] in
            guard let self else { return }
            repeat {
                isDirty = false
                await publishOnce()
            } while isDirty && wantsOnline
            syncTask = nil
        }
        syncTask = task
        await task.value
    }

    // MARK: - One publish

    private func publishOnce() async {
        retryTask?.cancel()
        guard !keyOpensNone(), !keyMismatch else {
            state = .error(keyMismatch ? .keyMismatch : .locked, wasOnline: isLive)
            return
        }
        state = .publishing(wasOnline: isLive)
        do {
            let inputs = try await source.inputs(now: now())
            // The go-online requirements gate only the first publish; a live page always gets her latest changes.
            if let blocker = PublishPayloads.blocker(inputs, pageExists: isLive) {
                state = .error(blocker, wasOnline: isLive)
                return
            }
            let profile = PublishPayloads.profile(
                inputs, now: now(), previousServices: lastProfile?.profile.services ?? []
            )
            let availability = PublishPayloads.availability(inputs, now: now())
            changeFailures.begin(profile, availability, confirmed: (lastProfile, lastAvailability))
            try await ensureAccountAndAddress(inputs)
            if try await adoptServedGeneration() {
                // Her page already uses a later key of hers: build the page again with it.
                await publishOnce()
                return
            }
            if profile != lastProfile {
                recordPublished(try await repository.publishProfile(profile))
                lastProfile = profile
                keyVerified = false
            }
            try await verifyServedKey(profile)
            if availability != lastAvailability {
                try await repository.publishAvailability(availability)
                lastAvailability = availability
            }
            isLive = true
            attempt = 0
            lastPublishedAt = now()
            changeFailures.succeeded()
            if let reason = PublishPayloads.closedReason(inputs) {
                state = .blocked(reason)
            } else {
                state = profile.profile.booking.acceptingBookings
                    ? .online : .paused(until: profile.profile.booking.pausedUntil)
            }
        } catch {
            fail(with: Self.failure(for: error))
        }
    }

    private func fail(with failure: PublishFailure) {
        if failure == .keyMismatch { keyMismatch = true }
        state = .error(failure, wasOnline: isLive)
        changeFailures.failed()
        if failure == .addressTaken { claimedSlug = nil }
        guard failure.isRetryable, wantsOnline else { return }
        let delay = retryDelays[min(attempt, retryDelays.count - 1)]
        attempt += 1
        retryTask = Task { [weak self, sleeper] in
            try? await sleeper(delay)
            guard !Task.isCancelled else { return }
            Task { await self?.syncNow() }
        }
    }
}
