//
//  ClientModeQuestionView.swift
//  BelloHub
//

import SwiftUI

/// One question in client mode (F9b), as the client's page shows it in the app's theme: the part and the place
/// ("Part 1 of 3 · Your health · Question 2 of 8"), the question, the answers, and the same line when it is missing.
/// Photos (F9c), files (F9d) and a signature step have their own parts.
struct ClientModeQuestionView: View {
    let viewModel: ClientModeViewModel
    let question: PublicForm.Question
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var problemFocused: Bool

    private var isLast: Bool { viewModel.questionIndex + 1 >= viewModel.steps.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SegmentedProgress(
                    done: viewModel.questionIndex, current: viewModel.questionIndex + 1,
                    total: viewModel.steps.count, area: .forms
                )
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(spoken: position, locale: locale)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("clientMode.position")
                    Text(verbatim: question.text)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("clientMode.question")
                }
                .fixedSize(horizontal: false, vertical: true)
                answer
                if let problem = viewModel.problem {
                    StatusLine(text: Text(words(for: problem)), icon: .alert, tone: .attention)
                        .accessibilityFocused($problemFocused)
                        .accessibilityIdentifier("clientMode.problem")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .onScrollPhaseChange { _, _ in viewModel.noteActivity() }
        .safeAreaInset(edge: .bottom) { footer }
        .onChange(of: viewModel.problem) { _, problem in problemFocused = problem != nil }
    }

    // MARK: - Answer

    @ViewBuilder
    private var answer: some View {
        switch question.kind {
        case .text:
            BelloNoteField(
                title: Text(verbatim: question.text), text: typed, prompt: "formPreview.textPlaceholder",
                showsTitle: false, identifier: "clientMode.text"
            )
        case .number:
            BelloTextField(
                titleText: Text(verbatim: question.text), text: typed, prompt: "formPreview.numberPlaceholder",
                showsTitle: false, identifier: "clientMode.number"
            )
            .keyboardType(.numbersAndPunctuation)
        case .singleChoice, .multipleChoice, .yesNo:
            choices
        case .photoRequest:
            ClientModePhotoRequestView(viewModel: viewModel, question: question)
        case .fileRequest:
            ClientModeFileRequestView(viewModel: viewModel, question: question)
        case .signature:
            ClientModeSignatureStepView(viewModel: viewModel, question: question)
        case .section:
            EmptyView()
        }
    }

    private var choices: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if question.kind == .multipleChoice {
                Text(FormsWording.kind(question.kind)).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            ListCard(dividerInset: Spacing.md) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    OptionCheckRow(
                        title: FormsWording.optionText(id: option.id, text: option.text, locale: locale),
                        isOn: viewModel.answers.isPicked(option.id, in: question)
                    ) { viewModel.pick(option.id, in: question) }
                        .padding(.horizontal, Spacing.md)
                        .accessibilityIdentifier("clientMode.option.\(index + 1)")
                }
            }
            .environment(\.isOnMist, false)
            .controlSize(.large)
        }
    }

    private var footer: some View {
        ClientModeFooter(
            title: isLast ? "clientMode.finish" : "clientMode.continue",
            identifier: isLast ? "clientMode.finish" : "clientMode.continue",
            isEnabled: !viewModel.isPreparing, isBusy: viewModel.saveState == .saving, action: viewModel.goOn
        ) {
            if viewModel.saveState == .failed {
                ErrorNotice(
                    message: words("clientMode.saveFailed"), actionTitle: "health.retry",
                    action: { Task { await viewModel.retrySave() } }
                )
                .accessibilityIdentifier("clientMode.saveFailed")
            }
            if !viewModel.isFirstQuestion {
                Button(action: viewModel.goBack) {
                    Text("common.back").frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("clientMode.back")
            }
        }
    }

    // MARK: - Words

    private var typed: Binding<String> {
        Binding { viewModel.answers.text(of: question) } set: { viewModel.write($0, for: question) }
    }

    /// "Part 1 of 3 · Your health · Question 2 of 8 · optional".
    private var position: String {
        let number = viewModel.questionIndex + 1
        let total = viewModel.steps.count
        var parts: [String] = []
        if let part = ClientModeRules.part(of: question.id, in: viewModel.page) {
            parts.append(LocalizedStringResource(
                "clientMode.part", defaultValue: "Part \(part.number) of \(part.total)"
            ).resolved(in: locale))
            if let heading = part.heading { parts.append(heading) }
        }
        parts.append(LocalizedStringResource("formPreview.position", defaultValue: "Question \(number) of \(total)")
            .resolved(in: locale))
        parts.append(words(question.isRequired ? "formPreview.required" : "formPreview.optional"))
        return parts.joined(separator: " · ")
    }

    private func words(for problem: ClientModeProblem) -> LocalizedStringResource {
        switch problem {
        case .required: LocalizedStringResource("formTest.problem.required")
        case .number:
            LocalizedStringResource(
                "formTest.problem.number",
                defaultValue: "Enter a number, like \(1.5.formatted(.number.locale(locale)))."
            )
        case .signature: LocalizedStringResource("clientMode.problem.signature")
        }
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        resource.resolved(in: locale)
    }
}
