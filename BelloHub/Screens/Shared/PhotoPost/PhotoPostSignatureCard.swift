//
//  PhotoPostSignatureCard.swift
//  BelloHub
//

import SwiftUI

/// Who signs the post: her name, her @ or both (D143o), and the Bello Hub mark. Without an @ the name always shows, and
/// one quiet row opens the place to write it.
struct PhotoPostSignatureCard: View {
    let name: String
    let handle: String?
    @Binding var showsName: Bool
    @Binding var showsHandle: Bool
    @Binding var showsMark: Bool
    /// Nil when there is nothing to add: she has an @, or no profile to keep it.
    var addHandle: (() -> Void)?

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            if let handle {
                ToggleRow(
                    title: text("photoPost.name"), subtitle: name, isOn: $showsName, identifier: "photoPost.name"
                )
                ToggleRow(
                    title: text("socialHandle.title"), subtitle: BidiIsolate.wrapLeftToRight(handle),
                    isOn: $showsHandle, identifier: "photoPost.handle", spokenSubtitle: handle
                )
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
            name: "Studio Marina", handle: "@studiomarina", showsName: .constant(true), showsHandle: .constant(true),
            showsMark: .constant(true)
        )
        PhotoPostSignatureCard(
            name: "Studio Marina", handle: nil, showsName: .constant(true), showsHandle: .constant(true),
            showsMark: .constant(true), addHandle: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
