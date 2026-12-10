//
//  ConsentReviewRules.swift
//  BelloHub
//

import Foundation

/// Whether a signed consent waits for her look (D231, canvas formularios-fluxos-2026-12 A23a, F12 and the lifecycle
/// table), with no IO. A consent the client signed away from her, by link, is "To review" like an answer to her form
/// until she opens its signed copy; then it is kept. One signed in front of her needs no look: a paper she noted
/// herself, and one signed in person on her iPhone (client mode). The rule reads that from the source alone, so a
/// new source counts as seen unless it is added here.
enum ConsentReviewRules {
    /// Signed by link and not opened yet: the shared "To review" chip, and a row in Alerts' "Answers to review".
    static func needsReview(_ consent: ConsentRecord) -> Bool {
        consent.isSigned && consent.source == .link && consent.seenAt == nil
    }

    /// She opened its signed copy: the first opening sets `seenAt`, which takes it out of "To review" everywhere. One
    /// already seen keeps its first date.
    static func opened(_ consent: ConsentRecord, now: Date) -> ConsentRecord {
        guard consent.seenAt == nil else { return consent }
        var opened = consent
        opened.seenAt = now
        return opened
    }

    /// What is stored when `incoming` is written over `stored`: the incoming record, whose seen mark never goes back.
    /// Seen wins, with its first date, so a copy read before she opened it (the same signature filed again from her
    /// other iPhone, an edit begun earlier) never brings the consent back to "To review".
    static func merged(_ incoming: ConsentRecord, over stored: ConsentRecord) -> ConsentRecord {
        var merged = incoming
        merged.seenAt = [incoming.seenAt, stored.seenAt].compactMap(\.self).min()
        return merged
    }
}
