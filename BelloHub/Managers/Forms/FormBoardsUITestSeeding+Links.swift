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
        // Marina's own Waiting part of Documents (A23a, A23a-link): the satisfaction form sent yesterday, opened this
        // morning; her skin link above is answered, so without these Documents had nothing waiting.
        let marinaWaiting = FormLinkRules.opened(
            FormLinkRules.shared(
                link(
                    406, 1, now.addingTimeInterval(-day),
                    form: LinkedForm(id: id(120), title: "Satisfação com o atendimento")
                ),
                via: .whatsApp, now: now.addingTimeInterval(-day)
            ),
            at: now.addingTimeInterval(-2 * hour)
        )
        // And one that expired two days ago with nothing back (the Waiting row says when it expired, with Resend).
        let marinaExpired = FormLinkRules.shared(
            link(407, 1, now.addingTimeInterval(-32 * day), form: LinkedForm(id: id(130), title: "Hábitos das unhas")),
            via: .whatsApp, now: now.addingTimeInterval(-32 * day)
        )
        let links = [
            shared, copied, marina, marinaWaiting, marinaExpired, bia, link(405, 5, now.addingTimeInterval(-40 * day))
        ]
        for link in links {
            try await repository.save(link)
        }
    }

    /// One of the plain forms (version 1, four questions) a link can point at instead of the skin form.
    private struct LinkedForm {
        let id: UUID
        let title: String
        let questions = 4
    }

    /// A link to the skin form's second version unless `form` names another.
    private static func link(_ last: Int, _ person: Int, _ date: Date, form: LinkedForm? = nil) -> FormLink {
        FormLink(
            id: id(last), clientID: id(person),
            target: .custom(formID: form?.id ?? skinFormID, version: form == nil ? 2 : 1),
            title: form?.title ?? "Acompanhamento da pele", questionCount: form?.questions ?? 5, createdAt: date,
            expiresAt: FormLinkRules.expiry(createdAt: date), sharedAt: nil, answeredAt: nil
        )
    }
}
#endif
