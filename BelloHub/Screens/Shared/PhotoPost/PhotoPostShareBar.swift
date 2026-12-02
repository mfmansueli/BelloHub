//
//  PhotoPostShareBar.swift
//  BelloHub
//

import SwiftUI

/// Share and Save, pinned at the foot of the editor: side by side while both fit, one under the other when they do
/// not. Share comes first and is the one main action. The pictures are drawn only when she saves or a place asks for
/// them.
struct PhotoPostShareBar: View {
    let items: [PostShareItem]
    let isSaving: Bool
    let save: () -> Void
    @State private var isSharing = false
    @Environment(\.locale) private var locale

    var body: some View {
        FittingRow(spacing: Spacing.sm, fillsWidth: true) {
            Button { isSharing = true } label: {
                Label { Text("photoPost.share") } icon: { Image(icon: .share) }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("photoPost.shareButton")
            Button(action: save) {
                Label { Text("photoPost.save") } icon: { Image(icon: .download) }
            }
            .buttonStyle(.belloSecondary)
            .buttonLoading(isSaving)
            .accessibilityLabel(Text("photoPost.save.label"))
            .accessibilityIdentifier("photoPost.saveButton")
        }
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
