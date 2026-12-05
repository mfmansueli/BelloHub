//
//  PhotoPostSignatureCard.swift
//  BelloHub
//

import SwiftUI

/// What the post says besides the photos: the day of each one (D143q), who signs it, her name, her @ or both (D143o),
/// and the Bello Hub mark. Without an @ the name always shows, and one quiet row opens the place to write it.
struct PhotoPostSignatureCard: View {
    let hasHandle: Bool
    @Binding var showsDates: Bool
    @Binding var showsName: Bool
    @Binding var showsHandle: Bool
    @Binding var showsMark: Bool
    /// Nil when there is nothing to add: she has an @, or no profile to keep it.
    var addHandle: (() -> Void)?

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            ToggleRow(title: text("photoPost.dates"), isOn: $showsDates, identifier: "photoPost.dates")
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
                .buttonStyle(.belloRow)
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
            hasHandle: true, showsDates: .constant(true), showsName: .constant(true), showsHandle: .constant(true),
            showsMark: .constant(true)
        )
        PhotoPostSignatureCard(
            hasHandle: false, showsDates: .constant(true), showsName: .constant(true), showsHandle: .constant(true),
            showsMark: .constant(true), addHandle: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
