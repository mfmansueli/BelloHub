//
//  ConsentPagesSheet.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// "View" on her document (F5b, D227): the pages exactly as the client will see them, one under the other, each with
/// its number, read from this screen's drawing or the vault.
struct ConsentPagesSheet: View {
    let pages: [ConsentAttachmentPage]
    let load: (String) async -> Data?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Spacing.md) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        PageView(page: page, number: index + 1, total: pages.count, load: load)
                            .accessibilityIdentifier("consentPages.page.\(index)")
                    }
                }
                .padding(Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("consentEditor.document.view"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("consentPages.close")
                }
            }
            .accessibilityIdentifier("consentPages.list")
        }
    }

    /// One page: its picture at its own shape, a placeholder of that shape until it is read.
    private struct PageView: View {
        let page: ConsentAttachmentPage
        let number: Int
        let total: Int
        let load: (String) async -> Data?
        @State private var image: UIImage?
        @State private var failed = false

        var body: some View {
            VStack(spacing: Spacing.xs) {
                Group {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFit()
                    } else {
                        Rectangle().fill(Palette.surface)
                            .aspectRatio(CGFloat(page.width) / CGFloat(max(page.height, 1)), contentMode: .fit)
                            .overlay { if failed { Image(icon: .document).foregroundStyle(Palette.ink2) } }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Radius.block))
                .accessibilityElement()
                .accessibilityLabel(Text(label))
                .accessibilityAddTraits(.isImage)
                Text(label)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            .task(id: page.sha256) {
                let data = await load(page.sha256)
                image = data.flatMap(UIImage.init(data:))
                failed = image == nil
            }
        }

        private var label: LocalizedStringResource {
            LocalizedStringResource("consentPages.page", defaultValue: "Page \(number) of \(total)")
        }
    }
}
