//
//  HealthMinorLine.swift
//  BelloHub
//

import SwiftUI

/// A health form filled in for someone under 18 (D17): one quiet line with the info icon, not a box (D125 level 1),
/// and under it the way to note the parent's or guardian's consent, which opens the consent sheet on that kind (D173).
struct HealthMinorLine: View {
    let onRecordConsent: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StatusLine(text: Text("healthAnswer.minor.title"), icon: .info)
                .accessibilityIdentifier("healthAnswer.minor")
            Button("healthAnswer.minor.recordConsent", action: onRecordConsent)
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("healthAnswer.minor.recordConsent")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    HealthMinorLine(onRecordConsent: {})
        .padding()
        .background(Palette.bg)
}
#endif
