//
//  ClientModeContentView.swift
//  BelloHub
//

import SwiftUI

/// The screens of client mode under one header ("For Ana · Hand back at the end"): a question, the consent, the
/// signature on its own screen in landscape, the selfie, the end; and the lock over them after two minutes idle.
/// Portrait while it is open, landscape only for the signature (`OrientationLock`, D241).
struct ClientModeContentView: View {
    @State private var viewModel: ClientModeViewModel
    let onEnd: (Bool) -> Void
    @State private var asksHandBack = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: @autoclosure () -> ClientModeViewModel, onEnd: @escaping (Bool) -> Void) {
        _viewModel = State(initialValue: viewModel())
        self.onEnd = onEnd
    }

    var body: some View {
        stage
            .safeAreaInset(edge: .top, spacing: 0) {
                // The end screen has its own Hand back as the primary (F9f, #27): no bar, so it is not there twice.
                if viewModel.stage != .done { header }
            }
            .background(Palette.bg.ignoresSafeArea())
            .overlay {
                if viewModel.isLocked {
                    ClientModeLockedView(viewModel: viewModel)
                        .transition(.opacity)
                }
            }
            .simultaneousGesture(TapGesture().onEnded { viewModel.noteActivity() })
            .task { await watchIdle() }
            .onAppear { OrientationLock.shared.lockPortrait() }
            .onDisappear { OrientationLock.shared.unlock() }
            .onChange(of: viewModel.isSigning) { _, isSigning in
                if isSigning { OrientationLock.shared.lockLandscape() } else { OrientationLock.shared.lockPortrait() }
            }
            .onChange(of: viewModel.hasEnded) { _, ended in
                guard ended else { return }
                onEnd(viewModel.didSave)
                dismiss()
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientMode")
    }

    @ViewBuilder
    /// Who the iPhone is for and Hand back; the end screen does without it.
    private var header: some View {
        ClientModeHeader(firstName: viewModel.firstName) {
            // Before the end she is asked first: what the client did so far would be lost.
            asksHandBack = true
        }
        .anchoredConfirmation(Text("clientMode.handBack.ask.title"), isPresented: $asksHandBack) {
            Button(role: .destructive) { Task { await viewModel.handBack() } } label: {
                Text("clientMode.handBack")
            }
            .accessibilityIdentifier("clientMode.handBack.confirm")
            Button(role: .cancel) {} label: { Text("clientMode.handBack.ask.keep") }
        } message: {
            Text(LocalizedStringResource(
                "clientMode.handBack.ask.message",
                defaultValue: "What \(viewModel.firstName) did so far won't be saved."
            ))
        }
    }

    @ViewBuilder private var stage: some View {
        switch viewModel.stage {
        case .question:
            if let question = viewModel.question {
                ClientModeQuestionView(viewModel: viewModel, question: question)
                    .id(question.id)
            }
        case .consent:
            ClientModeConsentView(viewModel: viewModel)
        case .signature(let target):
            ClientModeSignatureView(viewModel: viewModel, target: target)
        case .selfie:
            ClientModeSelfieView(viewModel: viewModel)
        case .done:
            ClientModeDoneView(viewModel: viewModel)
        }
    }

    /// Looks every second whether two minutes passed without a touch (F9h). Ends with the screen.
    private func watchIdle() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
            viewModel.checkIdle()
        }
    }
}
