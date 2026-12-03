//
//  FormPointsOfferLine.swift
//  BelloHub
//

import SwiftUI

/// The answer's form adds up no points: said quietly, with the way to set them up for the next sends.
struct FormPointsOfferLine: View {
    let setUp: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StatusLine(text: Text("formReview.noPoints"), icon: .info)
                .accessibilityIdentifier("formReview.noPoints")
            Button("formReview.noPoints.setUp", action: setUp)
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("formReview.noPoints.setUp")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    FormPointsOfferLine(setUp: {})
        .padding()
        .background(Palette.bg)
}
#endif
