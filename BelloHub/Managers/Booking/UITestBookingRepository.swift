//
//  UITestBookingRepository.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// A booking server in memory for UI-test launches (`-uiOnline fake`): the same answers the real one gives, with no
/// network, so a test can walk "go online" end to end. DEBUG only; no test plan calls the live backend.
actor UITestBookingRepository: BookingRepository {
    /// Addresses somebody else owns on this fake server.
    static let takenSlugs: Set<String> = ["ana", "taken"]
    /// A word nobody may own (a few of the server's reserved list).
    static let reservedSlugs: Set<String> = ["admin", "help", "support"]

    private(set) var publishedProfile: PublishProfileRequest?
    private(set) var publishedAvailability: PublishAvailabilityRequest?
    private var slug: String?
    private var servedKey: InboxPublicKey?
    /// A page her other device published and took offline (`-uiOnline otherDevice`, D205): this device never did.
    private var otherDevicePage: ServedPage?
    private var publishedAt = Date(timeIntervalSince1970: 1_800_000_000)

    /// `slug` makes the account known already (`-uiOnline returning`, ENTRY-05): a reinstall's setup.
    init(slug: String? = nil, pageFromAnotherDevice: Bool = false) {
        self.slug = slug
        if pageFromAnotherDevice, let slug {
            otherDevicePage = ServedPage(
                slug: slug, inboxKey: nil, acceptingBookings: false, pausedUntil: nil, updatedAt: publishedAt
            )
        }
    }

    func isSlugAvailable(_ slug: String) async throws -> SlugAvailability {
        if Self.reservedSlugs.contains(slug) { return .reserved }
        return Self.takenSlugs.contains(slug) ? .taken : .available
    }

    func ensureAccount(countryCode: String, locale: String) async throws -> AccountInfo {
        AccountInfo(
            uid: "fake-uid", appAccountToken: UUID().uuidString.lowercased(),
            registrations: .init(count: 0, freeLimit: 10), slug: slug
        )
    }

    func claimSlug(_ slug: String) async throws {
        if Self.takenSlugs.contains(slug) { throw BookingRepositoryError.slugTaken }
        self.slug = slug
    }

    @discardableResult
    func publishProfile(_ request: PublishProfileRequest) async throws -> Date? {
        guard slug != nil else { throw BookingRepositoryError.rejected }
        publishedProfile = request
        servedKey = nil
        otherDevicePage = nil
        publishedAt = publishedAt.addingTimeInterval(1)
        return publishedAt
    }

    func publishAvailability(_ request: PublishAvailabilityRequest) async throws {
        publishedAvailability = request
    }

    /// Like the server, the new key is what the page serves from now on (`updateInboxKey` writes the profile too).
    func updateInboxKey(_ key: InboxPublicKey, compromised: Bool) async throws {
        servedKey = key
    }

    func servedInboxKey(slug: String) async throws -> InboxPublicKey? {
        servedKey ?? publishedProfile?.profile.inboxKey
    }

    /// No web server in a UI test: the preview sheet gets a blank page, enough to see the sheet and its banner.
    func createPagePreview(_ request: PagePreviewRequest) async throws -> PagePreview {
        guard slug != nil else { throw BookingRepositoryError.rejected }
        guard let blank = URL(string: "about:blank") else { throw BookingRepositoryError.rejected }
        return PagePreview(url: blank, expiresAt: publishedAt.addingTimeInterval(30 * 60))
    }

    func servedPage(slug: String) async throws -> ServedPage? {
        guard let current = self.slug else { return nil }
        if let otherDevicePage { return otherDevicePage }
        return publishedProfile.map {
            ServedPage(
                slug: current, inboxKey: servedKey ?? $0.profile.inboxKey,
                acceptingBookings: $0.profile.booking.acceptingBookings, pausedUntil: $0.profile.booking.pausedUntil,
                updatedAt: publishedAt
            )
        }
    }
}
#endif
