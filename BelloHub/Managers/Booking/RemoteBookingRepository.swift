//
//  RemoteBookingRepository.swift
//  BelloHub
//

import Foundation

/// The booking server for real: each method is one owner function of firebase/functions/API.md section 6, called
/// through
/// the `CallableClient`. It builds nothing and decides nothing (`PublishPayloads` and `PublishingService` do); it only
/// speaks the contract and turns `ServerError` into `BookingRepositoryError`.
struct RemoteBookingRepository: BookingRepository {
    private let client: any CallableClient

    init(client: any CallableClient) {
        self.client = client
    }

    func isSlugAvailable(_ slug: String) async throws -> SlugAvailability {
        let answer: SlugAnswer = try await perform("isSlugAvailable", SlugRequest(slug: slug))
        if answer.available { return .available }
        switch answer.reason {
        case "taken": return .taken
        case "reserved": return .reserved
        default: return .invalid
        }
    }

    func ensureAccount(countryCode: String, locale: String) async throws -> AccountInfo {
        try await perform("ensureAccount", EnsureAccountRequest(countryCode: countryCode, locale: locale))
    }

    func claimSlug(_ slug: String) async throws {
        let _: SlugRequest = try await perform("claimSlug", SlugRequest(slug: slug), invalidIsSlug: true)
    }

    @discardableResult
    func publishProfile(_ request: PublishProfileRequest) async throws -> Date? {
        let published: Published = try await perform("publishProfile", request)
        return published.updatedAt
    }

    func publishAvailability(_ request: PublishAvailabilityRequest) async throws {
        let _: Published = try await perform("publishAvailability", request)
    }

    func updateInboxKey(_ key: InboxPublicKey, compromised: Bool) async throws {
        let _: Keyring = try await perform(
            "updateInboxKey", InboxKeyRequest(inboxKey: key, compromised: compromised ? true : nil)
        )
    }

    func servedInboxKey(slug: String) async throws -> InboxPublicKey? {
        try await servedPage(slug: slug)?.inboxKey
    }

    func servedPage(slug: String) async throws -> ServedPage? {
        do {
            let page: PublicPage = try await client.call("getPublicPage", SlugRequest(slug: slug))
            let booking = page.profile.booking
            return ServedPage(
                slug: page.profile.slug ?? slug, inboxKey: page.profile.inboxKey,
                acceptingBookings: booking?.acceptingBookings ?? false, pausedUntil: booking?.pausedUntil,
                updatedAt: page.profile.updatedAt
            )
        } catch ServerError.notFound {
            // No page at that address yet.
            return nil
        } catch let error as ServerError {
            throw Self.map(error)
        }
    }

    func createPagePreview(_ request: PagePreviewRequest) async throws -> PagePreview {
        try await perform("createPagePreview", request)
    }

    // MARK: - Mapping

    private func perform<Request: Encodable, Response: Decodable>(
        _ function: String, _ request: Request, invalidIsSlug: Bool = false
    ) async throws -> Response {
        do {
            return try await client.call(function, request)
        } catch let error as ServerError {
            throw Self.map(error, invalidIsSlug: invalidIsSlug)
        }
    }

    /// The one place a `ServerError` becomes a `BookingRepositoryError`.
    static func map(_ error: ServerError, invalidIsSlug: Bool = false) -> BookingRepositoryError {
        switch error {
        case .network: .unreachable
        case .unavailable, .rateLimited: .busy
        case .unauthenticated, .forbidden: .unauthenticated
        case .slugTaken: .slugTaken
        case .invalidArgument: invalidIsSlug ? .slugInvalid : .rejected
        case .conflict: .conflict
        // D132: a form link needs her booking page on the server first.
        case .unexpected(code: "NOT_PUBLISHED"): .notPublishedYet
        case .notFound, .notConfigured, .payloadTooLarge, .unexpected: .rejected
        }
    }

    // MARK: - Wire shapes

    private struct SlugRequest: Codable { let slug: String }
    private struct SlugAnswer: Decodable {
        let available: Bool
        let reason: String?
    }

    private struct EnsureAccountRequest: Encodable {
        let countryCode: String
        let locale: String
    }

    private struct InboxKeyRequest: Encodable {
        let inboxKey: InboxPublicKey
        let compromised: Bool?
    }

    private struct Published: Decodable {
        let updatedAt: Date
    }

    private struct Acknowledged: Decodable {
        let ok: Bool
    }

    private struct KeyringEntry: Decodable {
        let keyId: String
    }

    /// Only the address, the key, the booking switch and the time of the public page; every other field is ignored.
    private struct PublicPage: Decodable { let profile: PublicPageProfile }
    private struct PublicPageProfile: Decodable {
        let slug: String?
        let inboxKey: InboxPublicKey?
        let booking: PublicPageBooking?
        let updatedAt: Date?
    }
    private struct PublicPageBooking: Decodable {
        let acceptingBookings: Bool
        let pausedUntil: Date?
    }

    private struct Keyring: Decodable {
        let keyring: [KeyringEntry]
    }
}
