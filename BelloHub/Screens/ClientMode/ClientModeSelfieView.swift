//
//  ClientModeSelfieView.swift
//  BelloHub
//

import SwiftUI

/// "Now a selfie" (F9e-selfie, D191): right after "Done" on the signature, on its own screen, never with the
/// signature (D240: one thing per screen, no accidental touches). "Take selfie" opens the front camera; the photo
/// goes back to the consent beside the signature, each with its own Redo.
struct ClientModeSelfieView: View {
    let viewModel: ClientModeViewModel
    @State private var showsCamera = false
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if viewModel.consentState.drawing != nil {
                    StatusLine(text: Text("clientMode.selfie.signatureReady"), icon: .checkCircle, tone: .info)
                        .accessibilityIdentifier("clientMode.selfie.signatureReady")
                }
                Text("clientMode.selfie.title")
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("clientMode.selfie.title")
                Text(LocalizedStringResource(
                    "clientMode.selfie.why",
                    defaultValue: "So \(BidiIsolate.wrap(professional)) knows it was you who signed."
                ))
                .font(Typography.body)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                if viewModel.isPreparing {
                    StatusLine(text: Text("clientMode.photo.preparing"), icon: .camera, isBusy: true)
                }
                if viewModel.itemFailed {
                    StatusLine(text: Text("clientMode.item.failed"), icon: .alert, tone: .attention)
                }
                if !ClientModeCapture.isAvailable {
                    StatusLine(text: Text("clientMode.camera.unavailable"), icon: .camera)
                        .accessibilityIdentifier("clientMode.camera.unavailable")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("clientMode.selfie")
        .safeAreaInset(edge: .bottom) {
            ClientModeFooter(
                title: "clientMode.selfie.take", identifier: "clientMode.selfie.take",
                isEnabled: ClientModeCapture.isAvailable, isBusy: viewModel.isPreparing
            ) { showsCamera = true }
        }
        .clientModeCamera(isPresented: $showsCamera, front: true, viewModel: viewModel) { data in
            Task { await viewModel.takeSelfie(data) }
        }
    }

    /// Her first name, as the client knows her.
    private var professional: String {
        ClientModeRules.firstName(of: profile?.profile?.displayName ?? "")
    }
}
