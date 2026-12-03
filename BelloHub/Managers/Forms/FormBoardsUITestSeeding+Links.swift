//
//  FormBoardsUITestSeeding+Links.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The boards' links, one per state.
extension FormBoardsUITestSeeding {
    static func saveLinks(in repository: any ClientRecordRepository, now: Date) async throws {
        let shared = FormLinkRules.shared(link(401, 3, now.addingTimeInterval(-2 * day)), via: .whatsApp, now: now)
        let copied = FormLinkRules.shared(link(402, 4, now.addingTimeInterval(-day)), via: .copy, now: now)
        var asked = link(403, 1, now.addingTimeInterval(-3 * day))
        if state == .raced { asked = FormLinkRules.cancelRequested(asked, now: now.addingTimeInterval(-hour)) }
        let marina = FormLinkRules.answered(
            asked, answerID: newAnswerID, at: now.addingTimeInterval(-600)
        )
        let bia = FormLinkRules.answered(
            link(404, 2, now.addingTimeInterval(-4 * day)), answerID: id(202), at: now.addingTimeInterval(-day)
        )
        for link in [shared, copied, marina, bia, link(405, 5, now.addingTimeInterval(-40 * day))] {
            try await repository.save(link)
        }
    }

    private static func link(_ last: Int, _ person: Int, _ date: Date) -> FormLink {
        FormLink(
            id: id(last), clientID: id(person), target: .custom(formID: skinFormID, version: 2),
            title: "Acompanhamento da pele", questionCount: 5, createdAt: date,
            expiresAt: FormLinkRules.expiry(createdAt: date), sharedAt: nil, answeredAt: nil
        )
    }
}
#endif
