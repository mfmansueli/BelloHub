//
//  DayOffDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete these days off?" after a swipe on a day off (SET-21): a swipe is easy to make by mistake, and her page
/// offers times on those days again at once. The sheet's own Delete is a deliberate tap and does not ask.
struct DayOffDeletionDialog: ViewModifier {
    @Binding var dayOff: DayOff?
    let onDelete: (DayOff) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(
            Text("availability.dayOff.deleteConfirm.title"),
            isPresented: Binding(get: { dayOff != nil }, set: { if !$0 { dayOff = nil } }),
            titleVisibility: .visible, presenting: dayOff
        ) { dayOff in
            Button(role: .destructive) { onDelete(dayOff) } label: { Text("availability.dayOffSheet.delete") }
                .accessibilityIdentifier("availability.dayOff.deleteConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
                .accessibilityIdentifier("deletionDialog.cancelButton")
        } message: { _ in
            Text("availability.dayOff.deleteConfirm.message")
        }
    }
}
