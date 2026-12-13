//
//  SendQueueKindIcon.swift
//  BelloHub
//

/// The icon of each kind of message on Messages to send (MR-G2): one per kind, in the messages' area color. A table,
/// so eleven kinds read as one list (`SendQueueKindIconTests` checks that none is missing or repeated).
enum SendQueueKindIcon {
    static let icons: [SendQueueKind: Icon] = [
        .reminder: .bell, .aftercare: .sparkle, .howDidItGo: .chat, .reactionFollowUp: .drop, .noShow: .noShow,
        .cancelled: .close, .formReminder: .document, .followUpPhotos: .camera, .birthday: .star,
        .returnDue: .refresh, .notBack: .history
    ]

    static func icon(_ kind: SendQueueKind) -> Icon {
        icons[kind] ?? .send
    }
}
