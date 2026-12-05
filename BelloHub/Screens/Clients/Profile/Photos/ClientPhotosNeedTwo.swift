//
//  ClientPhotosNeedTwo.swift
//  BelloHub
//

import SwiftUI

/// With a single photo, what comparing needs: the camera repeats this photo's framing at the next visit (P2).
struct ClientPhotosNeedTwo: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("clientRecord.photos.needTwo.title")
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
            Text("clientRecord.photos.needTwo.message")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientRecord.photos.needTwo")
    }
}

#if DEBUG
#Preview {
    ClientPhotosNeedTwo().padding().background(Palette.bg)
}
#endif
