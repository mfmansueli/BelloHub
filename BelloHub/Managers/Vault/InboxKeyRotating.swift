//
//  InboxKeyRotating.swift
//  BelloHub
//

/// The generations of her sealed-mailbox key, for replacing it (docs/BREACH-PLAN.md section 4, docs/06 section 4.3).
/// Every generation is derived from the same seed, so a replacement needs no new secret: the next generation's public
/// key goes to the server, and once the server took it that generation becomes the current one here.
@MainActor
protocol InboxKeyRotating: AnyObject {
    /// The generation her booking page publishes now.
    var inboxGeneration: Int { get }
    /// The key of the generation after the current one, not in use yet. Throws `VaultError.locked` or `.noSeed`.
    func replacementInboxKey() throws -> InboxKeyReplacement
    /// Makes `generation` the current one, after the server accepted its key.
    func adoptInboxGeneration(_ generation: Int) throws
    /// Which of her generations has the public key `keyId`, looking a few past the current one; nil when none does.
    func inboxGeneration(forKeyID keyId: String) throws -> Int?
}
