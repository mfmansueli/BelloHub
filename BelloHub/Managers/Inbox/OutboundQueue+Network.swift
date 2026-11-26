//
//  OutboundQueue+Network.swift
//  BelloHub
//

import Foundation

extension OutboundQueue {
    /// The last attempt could not reach the server and the queue waits to retry: what she changes now goes out when
    /// she is back online. The toasts' "waiting" form reads this (docs/plans/toasts.md 1.3); a fresh failure that
    /// the queue has not met yet still reads false, so a toast never claims more than the queue knows.
    var waitsForNetwork: Bool { waitingOn == .unreachable }
}
