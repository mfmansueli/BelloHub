//
//  CompletionUndo.swift
//  BelloHub
//

import Foundation

/// The toast after she marks a visit completed away from its own screen (Visits to close, Before you start; rows W22
/// and W33 of docs/plans/toasts.md): "Visit completed" with Undo, because the card left or the sheet closed and nothing
/// on screen says it. Undo is true here: closing a visit tells the client nothing, and `AppointmentService.reopen`
/// puts it back at once (toasts.md section 3.1). The lasting path behind the button is the 15-minute "Undo
/// completion" link on the appointment itself.
@MainActor
struct CompletionUndo {
    let toasts: ToastService
    let appointments: AppointmentService
    let now: @Sendable () -> Date

    /// Raises the toast; `onReturn` when the sheet she tapped in is closing.
    func offer(for id: UUID, onReturn: Bool = false) {
        let action = ToastAction(.undo) { [self] in Task { await undo(id) } }
        if onReturn {
            toasts.showOnReturn(AgendaToast.visitCompleted, action: action)
        } else {
            toasts.show(AgendaToast.visitCompleted, action: action)
        }
    }

    /// The toast's Undo: the visit holds its time again, or the toast says why not.
    func undo(_ id: UUID) async {
        do {
            try await appointments.reopen(id: id, now: now())
            toasts.show(AgendaToast.reopened, feedback: .undone)
        } catch AppointmentTransitions.Refusal.closed {
            toasts.show(AgendaToast.undoTooLate, kind: .problem)
        } catch {
            toasts.show(AgendaToast.changeFailed, kind: .problem)
        }
    }
}
