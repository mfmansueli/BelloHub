//
//  ClientProfileView+Forms.swift
//  BelloHub
//

import SwiftUI

/// Her own forms on the client's record (FORMS-C, D133): the links still waiting, the answers (History, Documents,
/// "Para ver") and where each one opens. One answer opens its review; a link opens its status, or the answer it
/// brought once it was answered.
extension ClientProfileView {
    /// The links of this client still waiting for an answer, newest first (the hero's chip shows the first).
    var formLinks: [ClientFormLinkStatus] {
        ClientFormAnswers.waitingLinks(
            formLinkService?.links ?? [], clientID: viewModel.clientID, now: Date(),
            title: { FormLinkWords.title(of: $0, locale: locale) }
        )
    }

    /// Documents' "Waiting" (P6, A23a): the waiting links, then the ones that expired lately with nothing back.
    var documentLinks: [ClientFormLinkStatus] {
        ClientFormAnswers.documentLinks(
            formLinkService?.links ?? [], clientID: viewModel.clientID, now: Date(),
            title: { FormLinkWords.title(of: $0, locale: locale) }
        )
    }

    /// One line per answer to her forms, with her result once reviewed.
    var formAnswers: [ClientFormAnswerLine] {
        ClientFormAnswers.lines(
            viewModel.formResponses, version: { formsService?.version($1, of: $0) },
            rangeName: { FormsWording.rangeName($0, at: $1, locale: locale) }
        )
    }

    /// Changes whenever an answer arrives or is reviewed, so the record reads the vault again.
    var answersRevision: Int {
        formResponseService?.revision ?? 0
    }

    func openAnswer(_ responseID: UUID) {
        onRecord(.formResponse(clientID: viewModel.clientID, responseID: responseID))
    }

    /// A waiting link opens its status sheet; an answered one opens the answer it brought (her own forms; the health
    /// form opens its answers on the Health screen).
    func openLink(_ id: String) {
        let link = UUID(uuidString: id).flatMap { formLinkService?.link(id: $0) }
        if let link, let answerID = link.answerID {
            if link.target.isHealth { openHealthForm(answerID) } else { openAnswer(answerID) }
            return
        }
        onRecordSheet(.sendForm(clientID: viewModel.clientID, linkID: link?.id))
    }

    /// A30 (D237): "Send health form" for a client she just saved, on her record's first screen.
    @ViewBuilder
    func healthFormStep(_ snapshot: ClientProfileSnapshot) -> some View {
        if let onHealthFormStep {
            HealthFormNextStepCard(
                firstName: snapshot.client.firstName, identifierPrefix: "clientProfile",
                onSend: {
                    onAgendaSheet(.clientMessage(ClientMessageRequest(
                        clientID: viewModel.clientID, kind: .healthForm(appointmentID: nil)
                    )))
                    onHealthFormStep()
                },
                onLater: onHealthFormStep
            )
        }
    }
}
