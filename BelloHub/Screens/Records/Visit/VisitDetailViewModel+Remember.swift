//
//  VisitDetailViewModel+Remember.swift
//  BelloHub
//

import Foundation

extension VisitDetailViewModel {
    /// The sheet closed after keeping a line: the pill says so, with Undo (14D).
    func remembered(_ line: RememberedLine?) {
        guard let line else { return }
        // Held until the toast goes: Undo is still there once she leaves this page, and must still take the line out.
        toasts.showOnReturn(
            ClientRecordToast.remembered.message,
            action: ToastAction(.undo) { [self] in Task { await forgetAsync(line) } }
        )
    }

    /// Undo: the line leaves About; the visit stays as it is.
    func forgetAsync(_ line: RememberedLine) async {
        guard let repository = vault.repository, let clientID = record?.clientID else { return }
        do {
            guard let fresh = try await repository.client(id: clientID) else { return }
            try await repository.save(RememberedLines.removing(.line(line), from: fresh))
            toasts.show(ClientRecordToast.forgotten.message)
        } catch {
            let again = ToastAction(.tryAgain) { [self] in Task { await forgetAsync(line) } }
            toasts.show(ClientRecordToast.notForgotten.message, kind: .problem, action: again)
        }
    }
}
