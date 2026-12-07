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
/// - **She decides.** Nothing is published until she taps "Go online" (`goOnline()`); after that every change to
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
/// with no return date) and stops publishing changes; `goOnline()` reverses it.
@MainActor
@Observable
final class PublishingService {
    private(set) var state: PublishState = .notOnline
    /// When the last publish went through.
    private(set) var lastPublishedAt: Date?
    /// The server account, after the first `ensureAccount` of this session.
    private(set) var account: AccountInfo?
    /// The failed publishes that carried her change (toasts.md S69), read by `PublishFailureToaster`.
    let changeFailures = PublishChangeFailures()

    /// The booking server, shared with the screens that only need the address check.
    @ObservationIgnored let repository: any BookingRepository

    @ObservationIgnored private let source: any PublishingSource
    /// Her inbox key generations (form key replacement, one replaced on another iPhone); nil in previews and tests.
    @ObservationIgnored private let keys: (any InboxKeyRotating)?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private let debounce: Duration
    @ObservationIgnored private let retryDelays: [Duration]
    @ObservationIgnored private let sleeper: @Sendable (Duration) async throws -> Void

    @ObservationIgnored private var userID: String?
    @ObservationIgnored private var wantsOnline = false
    @ObservationIgnored private var isLive = false
    @ObservationIgnored private var claimedSlug: String?
    @ObservationIgnored private var lastProfile: PublishProfileRequest?
    @ObservationIgnored private var lastAvailability: PublishAvailabilityRequest?
    @ObservationIgnored private var attempt = 0
    /// The served inbox key was checked against the derived one since the profile last changed (docs/06 3.2).
    @ObservationIgnored private var keyVerified = false
    /// The page serves a key that is not hers: nothing is published until she retries.
    @ObservationIgnored private var keyMismatch = false
    /// The served key was compared with her later generations this session (`adoptServedGeneration`).
    @ObservationIgnored private var servedGenerationChecked = false
    @ObservationIgnored private var isDirty = false
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    @ObservationIgnored private var debounceTask: Task<Void, Never>?
    @ObservationIgnored private var retryTask: Task<Void, Never>?
    @ObservationIgnored private var listenTask: Task<Void, Never>?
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
        sleeper: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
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

    /// Sign-out: also forgets that she was online, so the next person to sign in on this phone starts offline.
    func clearForSignOut(userID: String) {
        for key in [DefaultsKey.publishingOnlineUserID, DefaultsKey.publishingStoppedUserID]
        where defaults.string(forKey: key) == userID {
            defaults.removeObject(forKey: key)
        }
        clear()
    }

    // MARK: - Actions

    /// Publishes her page now and keeps it published. Fire-and-forget for buttons.
    func goOnline() {
        Task { await goOnlineAsync() }
    }

    func goOnlineAsync() async {
        guard let userID else { return }
        wantsOnline = true
        defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        defaults.removeObject(forKey: DefaultsKey.publishingStoppedUserID)
        await syncNow()
    }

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
            try await repository.publishProfile(request)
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
                try await repository.publishProfile(profile)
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

    /// She took this page offline from this phone, and has not gone online since.
    private var wasStopped: Bool {
        guard let userID else { return false }
        return defaults.string(forKey: DefaultsKey.publishingStoppedUserID) == userID
    }

    private func forgetWanting() {
        wantsOnline = false
        defaults.removeObject(forKey: DefaultsKey.publishingOnlineUserID)
    }
}

// MARK: - Account, address and served key

/// In the same file as the class so these reach its private state (what the server already has this session).
extension PublishingService {
    /// The server account as the setup starts (ENTRY-05): idempotent, so a returning professional is recognized and
    /// keeps her address. Nil offline or on any failure: the setup then goes on as a first day.
    func setupAccount(countryCode: String, locale: String) async -> AccountInfo? {
        try? await knownAccount(countryCode: countryCode, locale: locale)
    }

    /// The account of this session, asked of the server once.
    private func knownAccount(countryCode: String, locale: String) async throws -> AccountInfo {
        if let account { return account }
        let info = try await repository.ensureAccount(countryCode: countryCode, locale: locale)
        account = info
        claimedSlug = info.slug
        return info
    }

    /// The server needs an account before anything else, and the address under her name before the page.
    private func ensureAccountAndAddress(_ inputs: PublishInputs) async throws {
        _ = try await knownAccount(countryCode: inputs.profile.regionCode, locale: inputs.profile.appLocaleID)
        guard let slug = inputs.setup.slug, slug != claimedSlug else { return }
        try await repository.claimSlug(slug)
        claimedSlug = slug
        // Claiming replaces the old address and removes its public page: publish the page again under the new one.
        lastProfile = nil
    }

    /// Once per profile change (and once per session): the key the page serves must be the derived one.
    private func verifyServedKey(_ profile: PublishProfileRequest) async throws {
        guard !keyVerified, let slug = claimedSlug else { return }
        try await InboxKeyVerifier(repository: repository).verify(expected: profile.profile.inboxKey, slug: slug) {
            try await repository.publishProfile(profile)
        }
        keyVerified = true
    }
}

// MARK: - Form key

/// In the same file so it reaches the publisher's private state (what was published and verified this session).
extension PublishingService {
    /// Replaces her form key when she thinks someone else has it (BREACH-PLAN section 4, D51): the next key goes to
    /// the server as a compromise and becomes current here once the server took it; old forms still open here.
    @discardableResult
    func replaceInboxKey() async throws -> InboxPublicKey {
        guard let keys, !keyOpensNone() else { throw PublishSourceError.locked }
        let replacement = try keys.replacementInboxKey()
        try await repository.updateInboxKey(replacement.key, compromised: true)
        try keys.adoptInboxGeneration(replacement.generation)
        // The server already put the new key on her page; the next publish sends it again and checks what is served.
        keyMismatch = false
        keyVerified = false
        lastProfile = nil
        if wantsOnline { await syncNow() }
        return replacement.key
    }

    /// Once per session, before the first publish: a page serving a later generation of her own key (replaced on
    /// another iPhone, or on this one before a restore from the 12 words) makes that generation current here, so the
    /// app never sends back a key the server closed as compromised. Only her seed derives those keys, so a match is
    /// hers; anything else is left to the integrity check after the publish.
    private func adoptServedGeneration() async throws -> Bool {
        guard !servedGenerationChecked, let keys, let slug = claimedSlug else { return false }
        servedGenerationChecked = true
        guard let served = try await repository.servedInboxKey(slug: slug),
              let generation = try keys.inboxGeneration(forKeyID: served.keyId),
              generation > keys.inboxGeneration else { return false }
        try keys.adoptInboxGeneration(generation)
        lastProfile = nil
        return true
    }
}
