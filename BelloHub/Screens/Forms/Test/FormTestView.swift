//
//  FormTestView.swift
//  BelloHub
//

import SwiftUI

/// Test: she answers her own form as the client, one question at a time, and then sees what she would get, with the
/// points and where they came from. Nothing is sent or kept: closing, locking or signing out forgets it.
struct FormTestView: View {
    @State private var run: FormTestRun
    /// "Go back and save", only from the builder of a form she may save.
    private let onBack: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(form: CustomForm, onBack: (() -> Void)? = nil) {
        _run = State(initialValue: FormTestRun(form: form))
        self.onBack = onBack
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("formTest.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("formTest.close")
                            .keyboardShortcut(.cancelAction)
                    }
                    if !run.isFirst || run.hasEnded {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { run.goBack() } label: { Text("common.back") }
                                .accessibilityIdentifier("formTest.back")
                        }
                    }
                }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    @ViewBuilder
    private var content: some View {
        if run.hasEnded {
            FormTestResultView(
                form: run.form, answers: run.answers(locale: locale), again: { run.restart() }, back: back
            )
        } else if let question = run.question {
            FormTestQuestionView(run: $run, question: question)
                .id(question.id)
        }
    }

    private var back: (() -> Void)? {
        onBack.map { save in
            {
                dismiss()
                save()
            }
        }
    }
}

#if DEBUG
#Preview {
    FormTestView(form: CustomForm(
        title: "Skin follow-up", questions: [CustomFormQuestion(text: "How has your skin felt?", kind: .text)],
        createdAt: Date()
    ))
}
#endif
