//
//  FormLinkFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

// Factories for the form-link tests (D132).

func makeFormLink(
    clientID: UUID = makeID(500), target: FormLinkTarget = .custom(formID: makeID(1), version: 1),
    createdAt: Date = formsNow, sharedAt: Date? = nil, answeredAt: Date? = nil, id: UUID = UUID()
) -> FormLink {
    FormLink(
        id: id, clientID: clientID, target: target, title: "Skin follow-up", questionCount: 5, createdAt: createdAt,
        expiresAt: FormLinkRules.expiry(createdAt: createdAt), sharedAt: sharedAt, answeredAt: answeredAt
    )
}

func makeFormResponse(
    clientID: UUID = makeID(500), formID: UUID = makeID(1), version: Int = 1, source: String = "item-1",
    receivedAt: Date = formsNow, reviewedAt: Date? = nil
) -> FormResponse {
    FormResponse(
        clientID: clientID, formID: formID, version: version, answers: makeAnswers([(10, choices(12))]),
        linkID: nil, sourceItemID: source, submittedAt: receivedAt, receivedAt: receivedAt, reviewedAt: reviewedAt
    )
}
