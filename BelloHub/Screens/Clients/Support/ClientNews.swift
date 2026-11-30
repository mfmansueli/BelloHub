//
//  ClientNews.swift
//  BelloHub
//

import Foundation

/// "Para ver" (D128): what arrived for one client and she has not looked at yet, and the one line the record shows
/// for it. One item opens directly; two or more open History with the new ones first. Nothing new, no line. Pure.
///
/// The sources today are the check-ins still in Alerts (sure to be hers, never a "looks like" match) and the health
/// forms imported and not opened. FORMS-C adds the answers to her own forms through `answers`: the single hook.
enum ClientNews {
    /// What the line says: one thing, or how many and of which kinds.
    enum Line: Equatable, Sendable {
        case one(ClientNewsItem)
        /// `kinds` in the order of `ClientNewsItem.Kind.allCases`, each once.
        case several(count: Int, kinds: [ClientNewsItem.Kind])
    }

    /// Her new things, newest first (ties by id, so the order never flickers).
    static func items(
        clientID: UUID, messages: [MailboxMessage], imports: [HealthFormImport], answers: [ClientNewsItem] = []
    ) -> [ClientNewsItem] {
        let checkins = messages.compactMap { message -> ClientNewsItem? in
            guard message.match?.clientID == clientID, case .checkin = message.content else { return nil }
            return ClientNewsItem(
                id: message.id, kind: .checkin, at: CheckinKeeping.sentAt(message), target: .mailboxItem(id: message.id)
            )
        }
        let forms = imports.filter { $0.clientID == clientID }.map {
            ClientNewsItem(
                id: $0.id, kind: .healthForm, at: $0.at, target: .healthForm(importID: $0.id, formID: $0.formID)
            )
        }
        return (checkins + forms + answers).sorted { ($0.at, $0.id) > ($1.at, $1.id) }
    }

    /// The record's line, nil when nothing is new.
    static func line(_ items: [ClientNewsItem]) -> Line? {
        guard let first = items.first else { return nil }
        guard items.count > 1 else { return .one(first) }
        let present = Set(items.map(\.kind))
        return .several(count: items.count, kinds: ClientNewsItem.Kind.allCases.filter(present.contains))
    }

    /// The clients with something new, for the list's "Para revisar" filter and its count.
    static func clientsWithNews(
        messages: [MailboxMessage], imports: [HealthFormImport], answers: [ClientNewsItem.Kind: Set<UUID>] = [:]
    ) -> [UUID: Set<ClientNewsItem.Kind>] {
        var result: [UUID: Set<ClientNewsItem.Kind>] = [:]
        for message in messages {
            guard let clientID = message.match?.clientID, case .checkin = message.content else { continue }
            result[clientID, default: []].insert(.checkin)
        }
        for item in imports { result[item.clientID, default: []].insert(.healthForm) }
        for (kind, clients) in answers {
            for clientID in clients { result[clientID, default: []].insert(kind) }
        }
        return result
    }
}
