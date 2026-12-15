//
//  ClientProfileView+News.swift
//  BelloHub
//

import Foundation

// MARK: - News and History (D128)

extension ClientProfileView {
    var news: [ClientNewsItem] {
        viewModel.news(messages: mailbox?.messages ?? [], imports: mailbox?.imports ?? [])
    }

    var newFormIDs: Set<UUID> {
        Set((mailbox?.imports ?? []).filter { $0.clientID == viewModel.clientID }.map(\.formID))
    }

    /// One new thing opens it; several open History with the new ones first.
    func openNews(_ line: ClientNews.Line) {
        switch line {
        case .one(let item): open(item.target)
        case .several: viewModel.showNewFirst()
        }
    }

    func open(_ target: ClientNewsItem.Target) {
        switch target {
        case .mailboxItem(let id): openMailboxItem(id)
        case .healthForm(_, let formID): openHealthForm(formID)
        case .formAnswer(let id): openAnswer(id)
        }
    }

    /// A check-in still in Alerts: its card there, where she keeps or deletes it.
    func openMailboxItem(_ id: String) {
        navigation?.open(NotificationDestination(tab: .alerts, screen: .alertsFocus(.mailboxItem(id: id))))
    }

    /// A health form's answers, on their own page (D173). The page marks a form that just arrived as seen, so it
    /// leaves "To see" whichever way she opens it.
    func openHealthForm(_ formID: UUID) {
        onOpen(.healthAnswer(clientID: viewModel.clientID, formID: formID))
    }

    /// "Send form": the form picker (health form and her own forms, D132), from the ⋯ menu and Documents.
    func sendForm() {
        onRecordSheet(.sendForm(clientID: viewModel.clientID))
    }

    /// A visit's line on History: a draft says "Continue" and opens the visit form on it (CV-HI1); the others open
    /// their details.
    func openTimelineVisit(_ visit: VisitSummary) {
        if visit.state == .draft {
            onVisitFlow(.continuing(visit.record))
        } else {
            openVisit(visit)
        }
    }

    func timelineActions(clientID: UUID) -> RecordTimelineActions {
        RecordTimelineActions(
            openVisit: openTimelineVisit, openRecord: { onRecord(.visit(recordID: $0)) },
            fillPending: { onVisitFlow(viewModel.pendingRecordRequest(for: $0)) },
            openIncident: { onRecordSheet(.incidentDetail(clientID: clientID, incidentID: $0.id)) },
            openMailboxItem: openMailboxItem, openHealthForm: openHealthForm, openAnswer: openAnswer,
            openLink: openLink, openAbout: viewModel.showAbout,
            organizePhotos: { onRecordSheet(.organizePhotos(clientID: clientID)) }
        )
    }
}
