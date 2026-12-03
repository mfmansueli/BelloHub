//
//  PhoneDisplayCache.swift
//  BelloHub
//

import Synchronization

/// The last numbers shown: a list draws the same ones again on every scroll, and each costs a call to the engine.
final class PhoneDisplayCache: Sendable {
    /// More than any screen shows; past it the cache starts again, which costs one call per number on the screen.
    private static let limit = 500

    private let shown = Mutex<[String: PhoneDisplay]>([:])

    subscript(_ e164: String) -> PhoneDisplay? {
        shown.withLock { $0[e164] }
    }

    func keep(_ display: PhoneDisplay, for e164: String) {
        shown.withLock { shown in
            if shown.count >= Self.limit { shown.removeAll(keepingCapacity: true) }
            shown[e164] = display
        }
    }
}
