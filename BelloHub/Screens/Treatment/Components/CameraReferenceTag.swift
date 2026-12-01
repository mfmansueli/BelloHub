//
//  CameraReferenceTag.swift
//  BelloHub
//

import SwiftUI

/// "Previous photo: Nov 2", or "No previous photo", on the camera preview's corner (the approved prototype): she
/// knows what she frames against before she lines it up.
struct CameraReferenceTag: View {
    /// The day the reference was taken, already formatted; nil when there is none.
    let day: String?

    @Environment(\.locale) private var locale

    var body: some View {
        Group {
            if let day {
                Text(spoken: LocalizedStringResource(
                    "treatmentFlow.camera.reference.tag", defaultValue: "Previous photo: \(day)"
                ), locale: locale)
            } else {
                Text("treatmentFlow.camera.reference.none")
            }
        }
        .font(Typography.footnoteStrong)
        .foregroundStyle(Palette.ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xxs)
        .background(Palette.surface, in: Capsule())
        .accessibilityIdentifier("treatmentFlow.camera.referenceTag")
    }
}

#Preview {
    VStack {
        CameraReferenceTag(day: "2 nov")
        CameraReferenceTag(day: nil)
    }
    .padding()
    .background(Palette.ink)
}
