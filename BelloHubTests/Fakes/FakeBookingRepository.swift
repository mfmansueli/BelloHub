//
//  FakeBookingRepository.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The booking server in a test: answers the address check from a table, records every call and what was published, and
/// fails as the app would offline or when the server refuses. Lives only in the tests target (CLAUDE.md section 3); the
/// app's own stand-ins are `OfflineBookingRepository` and, in DEBUG, `UITestBookingRepository`.
actor FakeBookingRepository: BookingRepository {
    private var answers: [String: SlugAvailability] = [:]
    private var failure: BookingRepositoryError?
    /// Failures per method name that are used up one by one (the nth call fails with the nth error, then it succeeds).
    private var scripted: [String: [BookingRepositoryError]] = [:]
    private var accountSlug: String?
    private(set) var checked: [String] = []
    /// Every call, as `name` or `name:argument`, in order.
    private(set) var calls: [String] = []
    private(set) var claimedSlugs: [String] = []
    private(set) var profiles: [PublishProfileRequest] = []
    private(set) var availabilities: [PublishAvailabilityRequest] = []
    private(set) var inboxKeys: [InboxPublicKey] = []
    /// The `compromised` flag of each `updateInboxKey`, in order.
    private(set) var compromisedFlags: [Bool] = []
    private var delay: Duration?
    private var servedKeyOverride: InboxPublicKey?
    private var servedPageOverride: ServedPage?
    /// The server's time of the last publish: each publish moves it on by a second.
    private(set) var pageUpdatedAt = TestClock.now
    private(set) var servedKeyReads = 0

    func setAnswer(_ answer: SlugAvailability, for slug: String) {
        answers[slug] = answer
    }

    /// Every call throws `error` until set back to nil.
    func setFailure(_ error: BookingRepositoryError?) {
        failure = error
    }

    /// The next calls to `method` fail with these errors, in order.
    func script(_ method: String, failures: [BookingRepositoryError]) {
        scripted[method] = failures
    }

    func setAccountSlug(_ slug: String?) {
        accountSlug = slug
    }

    func setDelay(_ value: Duration?) {
        delay = value
    }

    func isSlugAvailable(_ slug: String) async throws -> SlugAvailability {
        checked.append(slug)
        try await enter("isSlugAvailable", slug)
        return answers[slug] ?? .available
    }

    func ensureAccount(countryCode: String, locale: String) async throws -> AccountInfo {
        try await enter("ensureAccount", "\(countryCode)/\(locale)")
        return AccountInfo(
            uid: "uid", appAccountToken: "token", registrations: .init(count: 0, freeLimit: 10), slug: accountSlug
        )
    }

    func claimSlug(_ slug: String) async throws {
        try await enter("claimSlug", slug)
        claimedSlugs.append(slug)
        accountSlug = slug
    }

    @discardableResult
    func publishProfile(_ request: PublishProfileRequest) async throws -> Date? {
        try await enter("publishProfile", nil)
        profiles.append(request)
        servedPageOverride = nil
        pageUpdatedAt = pageUpdatedAt.addingTimeInterval(1)
        return pageUpdatedAt
    }

    func publishAvailability(_ request: PublishAvailabilityRequest) async throws {
        try await enter("publishAvailability", nil)
        availabilities.append(request)
    }

    func updateInboxKey(_ key: InboxPublicKey, compromised: Bool) async throws {
        try await enter("updateInboxKey", key.keyId)
        inboxKeys.append(key)
        compromisedFlags.append(compromised)
    }

    /// What the page serves: the last published key, or `servedKeyOverride` (a server that swapped it). Not recorded
    /// in `calls`, so the publish sequences the other tests check stay as they were.
    func servedInboxKey(slug: String) async throws -> InboxPublicKey? {
        servedKeyReads += 1
        if let servedKeyOverride { return servedKeyOverride }
        return profiles.last?.profile.inboxKey
    }

    /// The page as published, or `servedPageOverride` (her other iPhone published it, D204). Not recorded in `calls`.
    func servedPage(slug: String) async throws -> ServedPage? {
        if let servedPageOverride { return servedPageOverride }
        return profiles.last.map {
            ServedPage(
                slug: accountSlug ?? slug, inboxKey: $0.profile.inboxKey,
                acceptingBookings: $0.profile.booking.acceptingBookings, pausedUntil: $0.profile.booking.pausedUntil,
                updatedAt: pageUpdatedAt
            )
        }
    }

    /// Makes the server serve this page, as when her other iPhone published it (D204).
    private(set) var previews: [PagePreviewRequest] = []

    func createPagePreview(_ request: PagePreviewRequest) async throws -> PagePreview {
        try await enter("createPagePreview", nil)
        previews.append(request)
        return PagePreview(url: URL(string: "https://bellohub.app/v/token")!, expiresAt: TestClock.now)
    }

    func setServedPage(_ page: ServedPage?) {
        servedPageOverride = page
    }

    /// Makes the page serve this key whatever was published (nil = honest server).
    func setServedKeyOverride(_ key: InboxPublicKey?) {
        servedKeyOverride = key
    }

    // MARK: - Private

    private func enter(_ method: String, _ argument: String?) async throws {
        calls.append(argument.map { "\(method):\($0)" } ?? method)
        if let delay { try? await Task.sleep(for: delay) }
        if var queue = scripted[method], !queue.isEmpty {
            let error = queue.removeFirst()
            scripted[method] = queue
            throw error
        }
        if let failure { throw failure }
    }
}
