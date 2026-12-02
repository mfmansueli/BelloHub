//
//  CameraReviewChoices.swift
//  BelloHub
//

import SwiftUI

/// What she checks under the shot: "Before photo" in large letters with Change (the second chance to see the kind,
/// looking at the picture), and who can see it. Both are the shared menu row.
struct CameraReviewChoices: View {
    @Binding var kind: PhotoKind
    @Binding var visibility: PhotoVisibility
    let visibilities: [PhotoVisibility]
    let needsConsent: Bool
    let showsPrivacy: Bool

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            MenuRow(
                title: kind.photoTitle, selection: $kind,
                value: LocalizedStringResource("visitForm.change").resolved(in: locale), titleFont: Typography.subtitle
            ) {
                ForEach(PhotoKind.allCases) { kind in
                    Text(kind.title).tag(kind).accessibilityIdentifier("treatmentFlow.camera.kind.\(kind.rawValue)")
                }
            }
            .accessibilityIdentifier("treatmentFlow.camera.reviewKind")
            MenuRow(
                title: "treatmentFlow.camera.who", selection: $visibility,
                value: visibility.title.resolved(in: locale), titleFont: Typography.callout
            ) {
                ForEach(visibilities, id: \.self) { Text($0.title).tag($0) }
            }
            .accessibilityIdentifier("treatmentFlow.camera.visibilityPicker")
            if needsConsent {
                Text("treatmentFlow.camera.needsConsent").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showsPrivacy {
                FooterNote(text: "treatmentFlow.camera.private")
                    .padding(.top, Spacing.xs)
                    .accessibilityIdentifier("treatmentFlow.camera.privacy")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var kind = PhotoKind.before
    @Previewable @State var visibility = PhotoVisibility.professionalOnly
    CameraReviewChoices(
        kind: $kind, visibility: $visibility, visibilities: PhotoVisibility.allCases, needsConsent: true,
        showsPrivacy: true
    )
    .padding()
    .background(CameraPalette.surround)
    .preferredColorScheme(.dark)
}
#endif
