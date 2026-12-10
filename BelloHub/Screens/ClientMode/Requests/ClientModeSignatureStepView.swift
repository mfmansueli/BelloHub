//
//  ClientModeSignatureStepView.swift
//  BelloHub
//

import SwiftUI

/// A form's signature step in client mode (W5's in-person twin): the words above are the question; the client types
/// her full name, and the row opens the signature on its own screen, in landscape (F9e-assinar). Once drawn it shows
/// with Redo.
struct ClientModeSignatureStepView: View {
    let viewModel: ClientModeViewModel
    let question: PublicForm.Question

    private var signature: ClientModeSignature {
        viewModel.answers.signatures[question.id] ?? ClientModeSignature()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            BelloTextField(
                title: "clientMode.fullName", text: name, prompt: "clientMode.fullName.prompt", isSensitive: true,
                identifier: "clientMode.signature.name"
            )
            .textContentType(.name)
            ClientModeSignatureRow(
                drawing: signature.drawing, selfie: nil, asksSelfie: false,
                onSign: { viewModel.openSignature(.question(question.id)) },
                onRedoSelfie: {}
            )
        }
    }

    private var name: Binding<String> {
        Binding { signature.name } set: { viewModel.writeSignerName($0, for: question) }
    }
}
