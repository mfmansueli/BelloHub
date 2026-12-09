//
//  ClientModeConsentPage.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// One page of her document on a consent in client mode (F9e, D227): the picture at its own shape, its number, and,
/// when she asks for initials, "Initial" under it, which turns into "Initialled" once tapped.
struct ClientModeConsentPage: View {
    let viewModel: ClientModeViewModel
    let page: ConsentAttachmentPage
    let index: Int
    let total: Int
    let asksInitials: Bool
    @State private var image: UIImage?
    @State private var failed = false

    private var isInitialled: Bool { viewModel.consentState.initialled[index] != nil }

    var body: some View {
        VStack(spacing: Spacing.sm) {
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
            .accessibilityIdentifier("clientMode.page.\(index)")
            if asksInitials { initial }
        }
        .task(id: page.sha256) {
            let data = await viewModel.pageImage(sha256: page.sha256)
            image = data.flatMap(UIImage.init(data:))
            failed = image == nil
        }
    }

    @ViewBuilder
    private var initial: some View {
        if isInitialled {
            Label { Text("clientMode.initialled") } icon: { Image(icon: .checkCircle) }
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.sageText)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityLabel(Text(LocalizedStringResource(
                    "clientMode.initialled.page", defaultValue: "Page \(index + 1) initialled"
                )))
                .accessibilityIdentifier("clientMode.initialled.\(index)")
        } else {
            Button { viewModel.initial(page: index) } label: {
                Label { Text("clientMode.initial") } icon: { Image(icon: .signature) }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityLabel(Text(LocalizedStringResource(
                "clientMode.initial.page", defaultValue: "Initial page \(index + 1)"
            )))
            .accessibilityIdentifier("clientMode.initial.\(index)")
        }
    }

    private var label: LocalizedStringResource {
        LocalizedStringResource("consentPages.page", defaultValue: "Page \(index + 1) of \(total)")
    }
}
