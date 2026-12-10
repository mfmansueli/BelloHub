//
//  FormLinkStatusRules.swift
//  BelloHub
//

import Foundation

/// The one mapping from where a link stands (`FormLinkState`) and what became of its answer to the status she sees
/// (P6, D230), and when a chip shows at all. No IO: the screens and the tests read the same answers.
enum FormLinkStatusRules {
    /// How long after its expiry an expired link stays under "Waiting" with "Send again", unless a newer link of the
    /// same form went to the client meanwhile. After that it leaves the record quietly.
    static let expiredShownFor: TimeInterval = 7 * 86_400

    /// The status of a link. `answerIsNew` says whether the answer it brought still waits for her review (nil when
    /// that answer is not known here yet, which reads as "to review"). A link she turned off, or is turning off, has
    /// none: it leaves the list.
    static func status(of link: FormLink, answerIsNew: Bool?, now: Date) -> FormLinkStatus? {
        switch FormLinkRules.state(of: link, now: now) {
        case .created, .copied, .shared: .waiting
        case .answered: answerIsNew == false ? .kept : .toReview
        case .expired: .expired
        case .ending, .ended: nil
        }
    }

    /// Whether the answer a link brought still waits for her review: a signed consent until she opens its signed copy
    /// (D231, `ConsentReviewRules`), a health form while it is among the new ones, her own form's answer while it is
    /// not reviewed. Nil while the link brought no answer.
    static func answerIsNew(
        _ link: FormLink, newResponseIDs: Set<UUID>, newHealthFormIDs: Set<UUID>, newConsentIDs: Set<UUID> = []
    ) -> Bool? {
        guard let answerID = link.answerID else { return nil }
        if link.isConsent { return newConsentIDs.contains(answerID) }
        return link.target.isHealth ? newHealthFormIDs.contains(answerID) : newResponseIDs.contains(answerID)
    }

    /// "A chip only when it says something new" (canvas A23a): inside "Waiting" only Expired has one, inside "Kept"
    /// none; anywhere else every status shows its chip.
    static func showsChip(_ status: FormLinkStatus, in section: Section) -> Bool {
        switch section {
        case .waiting: status == .expired
        case .kept: false
        case .other: true
        }
    }

    /// Where a row sits, for `showsChip`.
    enum Section: Sendable {
        case waiting
        case kept
        case other
    }

    /// The expired links of one client the record still shows (with "Send again"): expired within `expiredShownFor`,
    /// and no newer link of the same form was made for her since.
    static func recentlyExpired(_ links: [FormLink], clientID: UUID, now: Date) -> [FormLink] {
        let mine = links.filter { $0.clientID == clientID && !$0.isPending }
        return mine.filter { link in
            FormLinkRules.state(of: link, now: now) == .expired
                && now.timeIntervalSince(link.expiresAt) < expiredShownFor
                && !mine.contains { $0.target.formID == link.target.formID && $0.createdAt > link.createdAt }
        }
    }
}
