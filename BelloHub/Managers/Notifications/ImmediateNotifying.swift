//
//  ImmediateNotifying.swift
//  BelloHub
//

/// Posts one local notification now (the app raises its own alert after a silent push brought a sealed form, docs/06
/// section 3.5), or at a later moment when quiet hours hold it (`LocalAlert.deliverAt`). The text is generic by
/// construction: the caller passes a kind and a localized title and body with no name in them. Behind a protocol so
/// the mailbox is tested without the notification center.
protocol ImmediateNotifying: Sendable {
    func post(id: String, threadID: String, title: String, body: String) async
    /// The same, with the payload a tap is routed by (`NotificationRoute`).
    func post(id: String, threadID: String, title: String, body: String, userInfo: [String: String]) async
    /// The same, with its payload and the moment it is delivered.
    func post(_ alert: LocalAlert) async
}

extension ImmediateNotifying {
    /// Fakes and the UI-test poster record the text only; the routing payload is the real poster's.
    func post(id: String, threadID: String, title: String, body: String, userInfo: [String: String]) async {
        await post(id: id, threadID: threadID, title: title, body: body)
    }

    func post(_ alert: LocalAlert) async {
        await post(
            id: alert.id, threadID: alert.threadID, title: alert.title, body: alert.body, userInfo: alert.userInfo
        )
    }
}
