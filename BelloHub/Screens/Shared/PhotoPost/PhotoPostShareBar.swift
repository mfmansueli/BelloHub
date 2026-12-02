//
//  PhotoPostShareBar.swift
//  BelloHub
//

import SwiftUI

/// Share, pinned at the foot of the editor. A `ShareLink` draws the pictures only when a place asks for them.
struct PhotoPostShareBar: View {
    let items: [PostShareItem]

    var body: some View {
        ShareLink(items: items) { _ in SharePreview(Text("photoPost.title")) } label: {
            Label { Text("photoPost.share") } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier("photoPost.shareButton")
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .background(Palette.bg)
    }
}
