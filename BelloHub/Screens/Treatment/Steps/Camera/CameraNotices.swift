//
//  CameraNotices.swift
//  BelloHub
//

import SwiftUI

/// One short line on the top corner of the picture, the most useful one now: what went wrong, too little light (only
/// while it lasts), the After's matched light, or the day of the earlier photo under the picture.
struct CameraNotices: View {
    let viewModel: CameraViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        Group {
            if viewModel.flow.failure == .photo {
                pill(Text("treatmentFlow.error.photo"), icon: .alert, isWarning: true, id: "failure")
            } else if viewModel.isLowLight {
                pill(Text("treatmentFlow.camera.lowLight"), icon: .alert, isWarning: true, id: "lowLight")
            } else if viewModel.matchesBefore {
                pill(Text("treatmentFlow.camera.matched"), icon: .lock, id: "matched")
            } else if viewModel.showsReference, viewModel.reference != nil, let day = viewModel.referenceDay {
                let text = viewModel.flow.formatters.dayMonth(day)
                pill(Text(spoken: LocalizedStringResource(
                    "treatmentFlow.camera.reference.tag", defaultValue: "Previous photo: \(text)"
                ), locale: locale), id: "referenceTag")
            }
        }
        // Read after everything she acts on; a change is announced when it happens.
        .accessibilitySortPriority(-0.5)
    }

    private func pill(_ text: Text, icon: Icon? = nil, isWarning: Bool = false, id: String) -> some View {
        CameraPill(text: text, icon: icon, isWarning: isWarning)
            .accessibilityIdentifier("treatmentFlow.camera.\(id)")
    }
}
