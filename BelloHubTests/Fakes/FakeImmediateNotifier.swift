//
//  FakeImmediateNotifier.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os

/// The local alerts the app would raise, recorded instead of shown, so a test can check how many there were, when they
/// arrive and that no name is in them.
final class FakeImmediateNotifier: ImmediateNotifying, Sendable {
    typealias Post = LocalAlert

    private let state = OSAllocatedUnfairLock(initialState: [Post]())

    var posts: [Post] { state.withLock { $0 } }

    func post(id: String, threadID: String, title: String, body: String) async {
        await post(LocalAlert(id: id, threadID: threadID, title: title, body: body))
    }

    func post(_ alert: LocalAlert) async {
        state.withLock { $0.append(alert) }
    }

    func post(id: String, threadID: String, title: String, body: String, userInfo: [String: String]) async {
        state.withLock {
            $0.append(Post(id: id, threadID: threadID, title: title, body: body, userInfo: userInfo))
        }
    }
}
