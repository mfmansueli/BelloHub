//
//  AgendaSheet.swift
//  BelloHub
//

import Foundation

/// The agenda's secondary flows, presented as sheets (CLAUDE.md: secondary flows are sheets). A screen sets an
/// `AgendaSheet?` state and adds `.agendaSheet(item:)`.
enum AgendaSheet: Hashable, Identifiable, Sendable {
    /// 3.1 NewAppointment, for a client and a time when the caller knows them.
    /// `prefill` carries what the hand-off already knows (the service of the visit just written, a reaction check).
    case newAppointment(clientID: UUID?, startsAt: Date?, prefill: NewAppointmentPrefill = NewAppointmentPrefill())
    /// 3.4 Reschedule.
    case reschedule(appointmentID: UUID)
    /// Edit appointment: the service and her private note of a visit that still holds its time (D62-7).
    case editAppointment(appointmentID: UUID)
    /// 3.5 CancelAppointment.
    case cancel(appointmentID: UUID)
    /// 3.6 MessageClient. `suggested` picks that reply first (Send aftercare after the visit); nil lets the visit
    /// choose (`MessageSuggestion`).
    case message(appointmentID: UUID, suggested: BuiltInQuickReply? = nil)
    /// 3.7 NoShowMark.
    case noShowMark(appointmentID: UUID)
    /// 3.3 BeforeYouStart.
    case beforeYouStart(appointmentID: UUID)
    /// 2.12 RunningLate.
    case runningLate(appointmentID: UUID)
    /// 6.6 BlockTime.
    case blockTime(day: Date?)
    /// 6.6 BlockTime on a block she already made, to change or remove it (WORK-13).
    case editBlock(TimeBlock)
    /// The blocks ahead, as a list (WORK-13).
    case blockList
    /// A follow-up, win-back or birthday message to a client (not about one visit).
    case clientMessage(ClientMessageRequest)

    var id: Self { self }
}
