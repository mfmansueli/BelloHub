//
//  AgendaDestinations.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Maps every `AgendaRoute` to its screen. Put it on the root of a tab's `NavigationStack`.
    func agendaDestinations() -> some View {
        navigationDestination(for: AgendaRoute.self) { route in
            switch route {
            case .appointment(let id): AppointmentView(appointmentID: id)
            case .weekGlance: WeekGlanceView()
            case .followUps(let filter): FollowUpsView(filter: filter)
            case .winBack: FollowUpsView(filter: .notBack)
            case .sessionPlan(let clientID, let planID): SessionPlanView(clientID: clientID, planID: planID)
            case .noShowHistory(let clientID): NoShowHistoryView(clientID: clientID)
            case .bookingRequest(let id): BookingRequestView(bookingID: id)
            case .rescheduleRequest(let id): RescheduleRequestView(requestID: id)
            case .clientRecord, .healthAnswer, .waitlist, .sendQueue, .formResponse, .consentCopy:
                otherDestination(route)
            }
        }
    }

    /// A client's screens opened from an agenda stack (an appointment, Home, an alert), and the lists opened from
    /// Alerts.
    @ViewBuilder
    private func otherDestination(_ route: AgendaRoute) -> some View {
        switch route {
        case .waitlist: WaitlistView()
        case .sendQueue: SendQueueView()
        case .healthAnswer(let clientID, let formID): ClientAnswerView(clientID: clientID, answer: .healthForm(formID))
        case .clientRecord(let clientID): ClientRecordScreen(clientID: clientID)
        case .formResponse(let clientID, let responseID):
            ClientAnswerView(clientID: clientID, answer: .form(responseID))
        case .consentCopy(let clientID, let consentID): ConsentCopyScreen(clientID: clientID, consentID: consentID)
        default: EmptyView()
        }
    }

    /// Presents the sheet an `AgendaSheet` names.
    func agendaSheet(item: Binding<AgendaSheet?>) -> some View {
        // Each sheet draws the toasts it raises while open; one that closes on save lands its toast beneath.
        belloSheet(item: item) { sheet in agendaSheetContent(sheet, item: item).toastHost(inPresentation: true) }
    }

    /// The visit's own sheets; the rest in `otherAgendaSheet` (two switches keep each one readable).
    @ViewBuilder
    private func agendaSheetContent(_ sheet: AgendaSheet, item: Binding<AgendaSheet?>) -> some View {
        switch sheet {
        case .newAppointment(let clientID, let startsAt, let prefill):
            NewAppointmentView(clientID: clientID, startsAt: startsAt, prefill: prefill)
        case .reschedule(let id): RescheduleView(appointmentID: id)
        case .editAppointment(let id):
            // "Change time" hands over to Reschedule: one sheet at a time.
            EditAppointmentView(appointmentID: id) { item.wrappedValue = .reschedule(appointmentID: id) }
        case .cancel(let id):
            // "Reschedule instead" hands over to Reschedule: one sheet at a time (WORK-09).
            CancelAppointmentView(appointmentID: id) { item.wrappedValue = .reschedule(appointmentID: id) }
        case .message(let id, let suggested): MessageClientView(appointmentID: id, suggested: suggested)
        case .noShowMark(let id): NoShowMarkView(appointmentID: id)
        default: otherAgendaSheet(sheet)
        }
    }

    @ViewBuilder
    private func otherAgendaSheet(_ sheet: AgendaSheet) -> some View {
        switch sheet {
        case .runningLate(let id): RunningLateView(appointmentID: id)
        case .blockTime(let day): BlockTimeView(day: day)
        case .editBlock(let block): BlockTimeView(day: nil, editing: block)
        case .blockList: BlockListView()
        case .clientMessage(let request): ClientMessageView(request: request)
        default: EmptyView()
        }
    }
}
