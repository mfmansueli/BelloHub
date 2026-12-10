//
//  ClientProfileView+Documents.swift
//  BelloHub
//

import SwiftUI

extension ClientProfileView {
    func documentActions(clientID: UUID) -> ClientDocumentActions {
        ClientDocumentActions(
            openForm: { openHealthForm($0) }, sendForm: sendForm,
            export: { onRecordSheet(.exportRecord(clientID: clientID)) }, openLink: openLink, openAnswer: openAnswer,
            changed: viewModel.refresh,
            askSignature: { onRecordSheet(.askSignature(clientID: clientID)) },
            openConsentCopy: { onRecordSheet(.consentCopy(clientID: clientID, consentID: $0)) },
            fillHere: { kind in
                onRecordSheet(.fillHere(
                    clientID: clientID, clientName: viewModel.snapshot?.client.name ?? "", kind: kind
                ))
            }
        )
    }
}
