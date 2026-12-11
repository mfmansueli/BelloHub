//
//  ClientModeHealthStart.swift
//  BelloHub
//

import Foundation

/// The health form handed over on her iPhone (D252): her health form today, one question per screen, with the client's
/// last answers in place when there are some. One door for every place that opens it: "Update here" in "Before you
/// start" and "Fill in a form" in Documents › Add (#4), so both ask the same questions the same way. Free, like the
/// health form; nothing leaves the iPhone.
@MainActor
enum ClientModeHealthStart {
    /// Nil when the vault is closed, she has no health form, or nothing is left to ask.
    static func request(
        clientID: UUID, clientName: String, source: HealthUpdateSource, professions: [ProfessionID], locale: Locale,
        now: Date = Date()
    ) async -> ClientModeRequest? {
        guard let snapshot = await source.read(
            clientID: clientID, professions: professions, localization: AppLocalization(locale: locale)
        ), let health = ClientModeHealth.make(
            snapshot,
            title: LocalizedStringResource("formSend.choice.health").resolved(in: locale),
            noneLabel: LocalizedStringResource("health.answer.none").resolved(in: locale), now: now
        ) else { return nil }
        return ClientModeRequest(clientID: clientID, clientName: clientName, health: health)
    }
}
