//
//  FormRememberFailureNotice.swift
//  BelloHub
//

import SwiftUI

/// Why an answer was not kept in a field, said over the button she tapped: nothing changed, or the field says something
/// else now and she checks again.
struct FormRememberFailureNotice: View {
    let failure: FormResponseReviewViewModel.FieldFailure
    let firstName: String

    var body: some View {
        switch failure {
        case .notSaved:
            InlineNotice(
                style: .warning, title: Text("formRemember.error.title"),
                message: Text(LocalizedStringResource(
                    "formRemember.error.message",
                    defaultValue: "Nothing changed in About \(firstName). Your choice is still here."
                ))
            )
            .accessibilityIdentifier("formRemember.error")
        case .changedMeanwhile:
            InlineNotice(style: .warning, title: "formRemember.changed.title", message: "formRemember.changed.message")
                .accessibilityIdentifier("formRemember.changed")
        }
    }
}
