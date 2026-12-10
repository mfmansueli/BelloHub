//
//  PublishingService+ServedPage.swift
//  BelloHub
//

import Foundation

// MARK: - Account, address and served page

/// D205: her page is one per account and the server holds it. These read it, adopt its address, and keep this device
/// from sending its copy over a newer page (2026-12-07: her second iPhone claimed an old address of hers, "teste", over
/// the live one).
extension PublishingService {
    /// Reads her page from the server: this device takes the address the server holds and shows the state the page is
    /// in. When another device published after this one, this device's copy goes out only with her next change here.
    func followServedPage() async {
        guard let userID, !keyOpensNone(), let inputs = try? await source.inputs(now: now()),
              let account = try? await knownAccount(
                  countryCode: inputs.profile.regionCode, locale: inputs.profile.appLocaleID
              ),
              self.userID == userID, !Task.isCancelled
        else { return }
        let here = PublishedHere(defaults: defaults)
        let slug: String
        switch ServedPageRule.address(
            account: account.slug, local: inputs.setup.slug, chosenHere: here.chosenAddress(userID: userID)
        ) {
        case .adopt(let served):
            try? await adoptAddress(served, inputs.profile.timeZoneID)
            slug = served
        case .keep:
            guard let current = account.slug else { return }
            slug = current
        case .claim:
            // Her new address goes to the server with her next publish.
            return
        }
        guard let page = try? await repository.servedPage(slug: slug), page.slug == slug,
              self.userID == userID, !Task.isCancelled
        else { return }
        let profile = PublishPayloads.profile(inputs, now: now(), previousServices: lastProfile?.profile.services ?? [])
        let newer = ServedPageRule.isNewerElsewhere(servedAt: page.updatedAt, publishedHere: here.date(userID: userID))
        let follow = ServedPageRule.follow(
            page, newerElsewhere: newer, localAccepting: profile.profile.booking.acceptingBookings
        )
        apply(follow, profile: profile, availability: PublishPayloads.availability(inputs, now: now()))
    }

    private func apply(
        _ follow: ServedPageRule.Follow, profile: PublishProfileRequest, availability: PublishAvailabilityRequest
    ) {
        guard let userID, follow != .keepLocal else { return }
        guard follow != .stopped else {
            forgetWanting()
            defaults.set(userID, forKey: DefaultsKey.publishingStoppedUserID)
            isLive = false
            state = .stopped
            return
        }
        wantsOnline = true
        defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        defaults.removeObject(forKey: DefaultsKey.publishingStoppedUserID)
        isLive = true
        // The page another device published stands: this copy goes out only with her next change here.
        lastProfile = profile
        lastAvailability = availability
        if case .paused(let until) = follow {
            state = .paused(until: until)
        } else {
            state = .online
        }
    }

    /// She saved a new address on this device (Share your link): this device claims it with its next publish.
    func chooseAddress(_ slug: String) {
        guard let userID else { return }
        PublishedHere(defaults: defaults).setChosenAddress(slug, userID: userID)
    }

    /// The server's time of a publish this device made.
    func recordPublished(_ date: Date?) {
        guard let userID, let date else { return }
        PublishedHere(defaults: defaults).setDate(date, userID: userID)
    }

    /// The server account as the setup starts (ENTRY-05): idempotent, so a returning professional is recognized and
    /// keeps her address. Nil offline or on any failure: the setup then goes on as a first day.
    func setupAccount(countryCode: String, locale: String) async -> AccountInfo? {
        try? await knownAccount(countryCode: countryCode, locale: locale)
    }

    /// The account of this session, asked of the server once.
    func knownAccount(countryCode: String, locale: String) async throws -> AccountInfo {
        if let account { return account }
        let info = try await repository.ensureAccount(countryCode: countryCode, locale: locale)
        account = info
        claimedSlug = info.slug
        return info
    }

    /// The server needs an account before anything else, and the address under her name before the page. The address
    /// the server holds wins unless she saved a new one on this device (D205).
    func ensureAccountAndAddress(_ inputs: PublishInputs) async throws {
        _ = try await knownAccount(countryCode: inputs.profile.regionCode, locale: inputs.profile.appLocaleID)
        guard let userID else { return }
        let here = PublishedHere(defaults: defaults)
        switch ServedPageRule.address(
            account: claimedSlug, local: inputs.setup.slug, chosenHere: here.chosenAddress(userID: userID)
        ) {
        case .keep:
            return
        case .adopt(let served):
            // The server publishes under the account's address whatever this device holds; this device shows it too.
            try? await adoptAddress(served, inputs.profile.timeZoneID)
        case .claim(let slug):
            try await repository.claimSlug(slug)
            claimedSlug = slug
            here.setChosenAddress(nil, userID: userID)
            // Claiming replaces the old address and removes its public page: publish the page again under the new one.
            lastProfile = nil
        }
    }

    /// Once per profile change (and once per session): the key the page serves must be the derived one.
    func verifyServedKey(_ profile: PublishProfileRequest) async throws {
        guard !keyVerified, let slug = claimedSlug else { return }
        try await InboxKeyVerifier(repository: repository).verify(expected: profile.profile.inboxKey, slug: slug) {
            self.recordPublished(try await repository.publishProfile(profile))
        }
        keyVerified = true
    }
}
