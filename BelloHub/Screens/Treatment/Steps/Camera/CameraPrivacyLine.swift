//
//  CameraPrivacyLine.swift
//  BelloHub
//

import SwiftUI

/// Where the photo goes, under the picture; on the review instead when there is no room here (D143h).
struct CameraPrivacyLine: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            // The icon takes the line's font, so it grows with the words of the one element it is part of.
            Image(icon: .lock).font(Typography.footnote).accessibilityHidden(true)
            Text("treatmentFlow.camera.private")
                .font(Typography.footnote)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(CameraPalette.note)
        .padding(.horizontal, Spacing.lg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("treatmentFlow.camera.privacy")
    }
}

#if DEBUG
#Preview {
    CameraPrivacyLine()
        .background(CameraPalette.surround)
}
#endif
