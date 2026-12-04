//
//  SendQueueRun.swift
//  BelloHub
//

import Foundation

/// One pass of "Send one by one" (D176): the messages it walks, in order, as they were when she started it, so the
/// list does not shift under her while she sends.
struct SendQueueRun: Identifiable, Equatable, Sendable {
    let id = UUID()
    let items: [SendQueueItem]

    /// The row she tapped first, then the others in their order.
    static func starting(with item: SendQueueItem, in items: [SendQueueItem]) -> [SendQueueItem] {
        [item] + items.filter { $0.id != item.id }
    }
}
