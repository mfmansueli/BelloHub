//
//  ClientModeSignatureView.swift
//  BelloHub
//

import SwiftUI

/// The signature's own screen (F9e-assinar, D241): the app turns to landscape by itself for it and back after "Done"
/// (`ClientModeContentView` asks `OrientationLock`). The pad takes the width; Cancel, "I can't draw: type my name",
/// Clear and Done sit beside it, away from the edges. "Done" goes on to the selfie when the consent asks for one.
struct ClientModeSignatureView: View {
    let viewModel: ClientModeViewModel
    let target: ClientModeSignatureTarget
    @State private var strokes = SignatureStrokes()
    @State private var typesName = false
    @State private var typedName = ""
    @State private var failed = false

    var body: some View {
        VStack(spacing: Spacing.md) {
            if typesName { typed } else {
                SignaturePad(strokes: $strokes, caption: signerName, onActivity: viewModel.noteActivity)
                    .frame(maxWidth: .infinity)
            }
            if failed {
                StatusLine(text: Text("clientMode.signature.failed"), icon: .alert, tone: .attention)
            }
            buttons
            #if DEBUG
            orientationMarker
            #endif
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.sm)
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientMode.signature")
        .onAppear { typedName = signerName }
    }

    // MARK: - Parts

    private var typed: some View {
        VStack(spacing: Spacing.sm) {
            BelloTextField(
                title: "clientMode.signature.typeName", text: $typedName, prompt: "clientMode.fullName.prompt",
                isSensitive: true, identifier: "clientMode.signature.typedName"
            )
            .textContentType(.name)
            if let preview = SignatureImageRenderer.png(typedName: typedName) {
                DataImage(data: preview, contentMode: .fit)
                    .frame(maxWidth: .infinity, maxHeight: 96)
                    .background(SignaturePalette.paper)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                    .accessibilityHidden(true)
            }
        }
    }

    private var buttons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) { buttonItems }
            VStack(spacing: Spacing.xs) { buttonItems }
        }
    }

    @ViewBuilder
    private var buttonItems: some View {
        Button(action: viewModel.cancelSignature) { Text("common.cancel").frame(minHeight: Spacing.touchTarget) }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("clientMode.signature.cancel")
        Spacer(minLength: Spacing.sm)
        Button { typesName.toggle() } label: {
            Text(typesName ? "clientMode.signature.draw" : "clientMode.signature.cantDraw")
                .frame(minHeight: Spacing.touchTarget)
        }
        .buttonStyle(.belloLink)
        .accessibilityIdentifier("clientMode.signature.typeToggle")
        if !typesName {
            Button { strokes.clear() } label: { Text("clientMode.signature.clear") }
                .buttonStyle(.belloSecondary)
                .disabled(strokes.strokes.isEmpty)
                .accessibilityIdentifier("clientMode.signature.clear")
        }
        Button(action: done) { Text("clientMode.signature.done") }
            .buttonStyle(.belloPrimary)
            .disabled(!canFinish)
            .accessibilityIdentifier("clientMode.signature.done")
    }

    #if DEBUG
    /// UI tests (`-uiTesting`) do not turn the simulator (`OrientationLock.simulatesRotation`): this says what the
    /// screen asked for, so a test can check it.
    @ViewBuilder
    private var orientationMarker: some View {
        if LaunchOptions.current.isUITesting {
            Text(verbatim: OrientationLock.shared.isLandscape ? "landscape" : "portrait")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("clientMode.debug.orientation")
        }
    }
    #endif

    // MARK: - Actions

    private var canFinish: Bool {
        typesName ? !typedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty : strokes.hasInk
    }

    private func done() {
        let png = typesName
            ? SignatureImageRenderer.png(typedName: typedName) : SignatureImageRenderer.png(strokes: strokes.strokes)
        guard let png else {
            failed = true
            return
        }
        viewModel.finishSignature(png)
    }

    /// The name already typed on the consent or the step, shown under the line.
    private var signerName: String {
        switch target {
        case .consent: viewModel.consentState.name
        case .question(let id): viewModel.answers.signatures[id]?.name ?? ""
        }
    }
}
