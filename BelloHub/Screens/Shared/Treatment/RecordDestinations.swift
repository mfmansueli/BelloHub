//
//  RecordDestinations.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Maps every `RecordRoute` to its screen. Put it on the root of a `NavigationStack`.
    func recordDestinations() -> some View {
        navigationDestination(for: RecordRoute.self) { route in
            switch route {
            case .history(let clientID): RecordHistoryView(clientID: clientID)
            case .visit(let recordID): VisitDetailView(recordID: recordID)
            case .formResponse(let clientID, let responseID):
                FormResponseReviewView(clientID: clientID, responseID: responseID)
            }
        }
    }

    /// Pushes the record screen `item` names, for a screen that is itself pushed on a stack without
    /// `.recordDestinations()` (an appointment, a client record opened from another tab).
    func recordDestination(item: Binding<RecordRoute?>) -> some View {
        navigationDestination(item: item) { route in
            switch route {
            case .history(let clientID): RecordHistoryView(clientID: clientID)
            case .visit(let recordID): VisitDetailView(recordID: recordID)
            case .formResponse(let clientID, let responseID):
                FormResponseReviewView(clientID: clientID, responseID: responseID)
            }
        }
    }

    /// Presents the sheet a `RecordSheet` names.
    func recordSheet(item: Binding<RecordSheet?>) -> some View {
        belloSheet(item: item) { sheet in recordSheetContent(sheet).toastHost(inPresentation: true) }
    }

    @ViewBuilder
    private func recordSheetContent(_ sheet: RecordSheet) -> some View {
        switch sheet {
        case .incident(let clientID, let appointmentID, let recordID, let prefill):
            IncidentView(clientID: clientID, appointmentID: appointmentID, recordID: recordID, prefill: prefill)
        case .incidentDetail(let clientID, let incidentID):
            IncidentDetailView(clientID: clientID, incidentID: incidentID)
        case .exportRecord(let clientID): ExportRecordView(clientID: clientID)
        case .organizePhotos(let clientID): OrganizePhotosView(clientID: clientID)
        case .sendForm(let clientID, let linkID):
            FormSendSheet(clientID: clientID, linkID: linkID) { name, start, onSaved in
                FormSendNewFormView(clientName: name, start: start, onSaved: onSaved)
            }
        case .consentCopy(let clientID, let consentID):
            NavigationStack {
                ConsentCopyScreen(clientID: clientID, consentID: consentID, showsClose: true)
            }
        case .fillHere(let clientID, let clientName, let kind):
            ClientModeChooserSheet(clientID: clientID, clientName: clientName, kind: kind)
        case .askSignature(let clientID):
            FormSendSheet(clientID: clientID, purpose: .signature) { name, start, onSaved in
                FormSendNewFormView(clientName: name, start: start, onSaved: onSaved)
            }
        }
    }

    /// Presents the treatment flow full screen.
    func treatmentFlow(item: Binding<TreatmentFlowRequest?>) -> some View {
        belloFullScreenCover(item: item) { request in
            TreatmentFlowView(request: request).toastHost(inPresentation: true)
        }
    }
}
