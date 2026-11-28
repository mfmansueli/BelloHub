//
//  DayOffDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete these days off?" after a swipe on a day off (SET-21): a swipe is easy to make by mistake, and her page
/// offers times on those days again at once. The sheet's own Delete is a deliberate tap and does not ask.
private struct DayOffDeletionDialog: ViewModifier {
    @Binding var dayOff: DayOff?
    let anchor: ConfirmationAnchor
    let onDelete: (DayOff) -> Void

    func body(content: Content) -> some View {
        content.anchoredConfirmation(
            Text("availability.dayOff.deleteConfirm.title"), item: $dayOff, anchor: anchor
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

extension View {
    /// Asks before deleting `dayOff` (set it to present the dialog); `onDelete` runs when she agrees. `anchor`: as
    /// `deletionDialog`'s (the list's rows, so the question points at the day off she swiped).
    func dayOffDeletionDialog(
        _ dayOff: Binding<DayOff?>, anchor: ConfirmationAnchor = .control, onDelete: @escaping (DayOff) -> Void
    ) -> some View {
        modifier(DayOffDeletionDialog(dayOff: dayOff, anchor: anchor, onDelete: onDelete))
    }
}
