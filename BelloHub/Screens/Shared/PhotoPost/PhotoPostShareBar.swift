//
//  PhotoPostShareBar.swift
//  BelloHub
//

import SwiftUI

/// Share, pinned at the foot of the editor. The pictures are drawn only when a place asks for them.
struct PhotoPostShareBar: View {
    let items: [PostShareItem]
    @State private var isSharing = false
    @Environment(\.locale) private var locale

    var body: some View {
        Button { isSharing = true } label: {
            Label { Text("photoPost.share") } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier("photoPost.shareButton")
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .background(Palette.bg)
        .systemSheet(isPresented: $isSharing) {
            PostShareSheet(
                items: items, title: LocalizedStringResource("photoPost.title").resolved(in: locale)
            ) { isSharing = false }
            .presentationDetents([.medium, .large])
        }
    }
}
