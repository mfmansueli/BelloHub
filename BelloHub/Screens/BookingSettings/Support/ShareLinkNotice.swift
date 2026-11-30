//
//  ShareLinkNotice.swift
//  BelloHub
//

import Foundation

/// The one notice about her page on Share your link (D125): why the live page takes no bookings, why the last publish
/// failed, or the page's status line (online, offline, not online yet).
enum ShareLinkNotice: Hashable, Identifiable, Sendable {
    case publishBlocked
    case publishFailure
    case status

    var id: Self { self }
}
