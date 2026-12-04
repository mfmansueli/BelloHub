//
//  FakePublishingSource.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// What `PublishingService` reads, in a test: the inputs are a value the test edits, and `fireChange()` plays
/// "something changed in her vault". With `prefs` set, the reminder time is read from that store, as the app's
/// source reads it from her notification prefs.
@MainActor
final class FakePublishingSource: PublishingSource {
    var value: PublishInputs
    var error: (any Error)?
    var prefs: (any NotificationPrefsStoring)?
    private(set) var readCount = 0
    private var continuations: [AsyncStream<Void>.Continuation] = []

    /// How many times the service subscribed to the changes (it does so in a task, a moment after `start`).
    var subscriptions: Int { continuations.count }

    init(_ value: PublishInputs = makePublishInputs()) {
        self.value = value
    }

    func inputs(now: Date) async throws -> PublishInputs {
        readCount += 1
        if let error { throw error }
        if let prefs { value.reminderTimeMinutes = prefs.load().reminderTimeMinutes }
        return value
    }

    func changes() -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream<Void>.makeStream()
        continuations.append(continuation)
        return stream
    }

    /// Plays one vault change.
    func fireChange() {
        continuations.forEach { $0.yield() }
    }

    func update(_ edit: (inout PublishInputs) -> Void) {
        edit(&value)
    }
}
