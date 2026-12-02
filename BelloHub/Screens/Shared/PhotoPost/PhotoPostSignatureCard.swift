//
//  PhotoPostSignatureCard.swift
//  BelloHub
//

import SwiftUI

/// Who signs the post: her name, her @ or both (D143o), and the Bello Hub mark. Without an @ the name always shows, and
/// one quiet row opens the place to write it.
struct PhotoPostSignatureCard: View {
    let hasHandle: Bool
    @Binding var showsName: Bool
    @Binding var showsHandle: Bool
    @Binding var showsMark: Bool
    /// Nil when there is nothing to add: she has an @, or no profile to keep it.
    var addHandle: (() -> Void)?

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            // The post above shows the words themselves; a long @ here would break at the large text sizes.
            if hasHandle {
                ToggleRow(title: text("photoPost.name"), isOn: $showsName, identifier: "photoPost.name")
                ToggleRow(title: text("socialHandle.title"), isOn: $showsHandle, identifier: "photoPost.handle")
            }
            ToggleRow(title: text("photoPost.mark"), isOn: $showsMark, identifier: "photoPost.mark")
            if let addHandle {
                Button(action: addHandle) {
                    AddRowLabel(title: "photoPost.handle.add").padding(.horizontal, Spacing.md)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("photoPost.handle.addButton")
            }
        }
    }

    private func text(_ key: LocalizedStringResource) -> String { key.resolved(in: locale) }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.lg) {
        PhotoPostSignatureCard(
            hasHandle: true, showsName: .constant(true), showsHandle: .constant(true), showsMark: .constant(true)
        )
        PhotoPostSignatureCard(
            hasHandle: false, showsName: .constant(true), showsHandle: .constant(true), showsMark: .constant(true),
            addHandle: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
