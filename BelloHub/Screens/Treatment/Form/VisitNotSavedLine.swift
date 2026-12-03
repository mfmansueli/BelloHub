//
//  VisitNotSavedLine.swift
//  BelloHub
//

import SwiftUI

/// The line at the top of "Register visit" when a save did not work (10P): what she wrote is still there, with a retry.
/// Everything else about saving is the screen's subtitle (`VisitAutosaveText`).
struct VisitNotSavedLine: View {
    let onRetry: () -> Void

    var body: some View {
        // Retry beside the line only while both fit whole; under it otherwise (ROW-1).
        LineWithAction(action: .button(
            Text("treatmentFlow.retry"), identifier: "visitForm.autosave.retry", perform: onRetry
        )) {
            StatusLine(text: Text("visitForm.autosave.failed"), icon: .alert, tone: .attention)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitForm.autosave")
    }
}
