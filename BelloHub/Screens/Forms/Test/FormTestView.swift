//
//  FormTestView.swift
//  BelloHub
//

import SwiftUI

/// Test: she answers her own form as the client, from the introduction to "Check your answers", and then sees what she
/// would get, with the points and where they came from, and where its photos and files would land; Back goes to any
/// answer again, even from there. The screens look like the client's page (D188, E): her name on top, the message the
/// client gets first, and a lilac strip that says it is a test. Nothing is sent or kept: closing, locking or signing
/// out forgets it.
struct FormTestView: View {
    @State private var run: FormTestRun
    /// "Go back and save", only from the builder of a form she may save.
    private let onBack: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(AppLockService.self) private var lock: AppLockService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    init(form: CustomForm, onBack: (() -> Void)? = nil) {
        _run = State(initialValue: FormTestRun(form: form))
        self.onBack = onBack
    }

    var body: some View {
        NavigationStack {
            content
                .safeAreaInset(edge: .top, spacing: 0) { FormTestStrip() }
                .onClientMist(nil)
                .navigationTitle(Text("formTest.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("formTest.close")
                            .keyboardShortcut(.cancelAction)
                    }
                    if !run.isFirst {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { run.goBack() } label: { Text("common.back") }
                                .accessibilityIdentifier("formTest.back")
                        }
                    }
                }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onChange(of: lock?.isLocked) { _, isLocked in run.lockChanged(isLocked: isLocked ?? false) }
    }

    @ViewBuilder
    private var content: some View {
        switch run.step {
        case .intro:
            FormTestIntroView(page: run.page, professionalName: professionalName) { run.goOn(locale: locale) }
        case .question:
            if let question = run.question {
                FormTestQuestionView(run: $run, question: question)
                    .id(question.id)
            }
        case .review:
            FormTestReviewView(run: $run)
        case .result:
            FormTestResultView(
                form: run.form, answers: run.answers(locale: locale), again: { run.restart() }, back: back,
                fixPoints: onBack == nil ? nil : { dismiss() }
            )
        }
    }

    private var professionalName: String { profile?.profile?.displayName ?? "" }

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
