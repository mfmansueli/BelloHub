//
//  PublishingService+FormKey.swift
//  BelloHub
//

import Foundation

// MARK: - Form key

/// Her form key on the page: what was published and verified this session lives in `PublishingService`.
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
    func adoptServedGeneration() async throws -> Bool {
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
