//
//  FormTestQuestionView.swift
//  BelloHub
//

import SwiftUI

/// One question of the test, as the client's page shows it: where it is, whether it must be answered, the answers, and
/// the same line when it is missing.
struct FormTestQuestionView: View {
    @Binding var run: FormTestRun
    let question: PublicForm.Question
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var problemFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SegmentedProgress(
                    done: run.index, current: run.index + 1, total: run.page.questions.count, area: .forms
                )
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(verbatim: position)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                    Text(verbatim: question.text)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("formTest.question")
                }
                .fixedSize(horizontal: false, vertical: true)
                answer
                if let problem = run.problem {
                    StatusLine(text: Text(words(for: problem)), icon: .alert, tone: .attention)
                        .accessibilityFocused($problemFocused)
                        .accessibilityIdentifier("formTest.problem")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { footer }
        .onChange(of: run.problem) { _, problem in problemFocused = problem != nil }
    }

    // MARK: - Parts

    @ViewBuilder
    private var answer: some View {
        switch question.kind {
        case .text:
            BelloNoteField(
                title: Text(verbatim: question.text), text: typed, prompt: "formPreview.textPlaceholder",
                showsTitle: false, identifier: "formTest.text"
            )
        case .number:
            BelloTextField(
                titleText: Text(verbatim: question.text), text: typed, prompt: "formPreview.numberPlaceholder",
                showsTitle: false, identifier: "formTest.number"
            )
            .keyboardType(.numbersAndPunctuation)
        case .singleChoice, .multipleChoice, .yesNo:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                // A list with a check looks the same for one answer and for several: the words say which.
                if question.kind == .multipleChoice {
                    Text(FormsWording.kind(question.kind)).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                        OptionCheckRow(
                            title: FormsWording.optionText(id: option.id, text: option.text, locale: locale),
                            isOn: run.isPicked(option.id, in: question)
                        ) { run.pick(option.id, in: question) }
                            .padding(.horizontal, Spacing.md)
                            .accessibilityIdentifier("formTest.option.\(index + 1)")
                    }
                }
                .environment(\.isOnMist, false)
                .controlSize(.large)
            }
        case .photoRequest, .fileRequest:
            FormTestRequestCard(question: question)
        case .signature:
            // The test run shows the words; drawing a signature is the client's, on the link.
            Text("formTest.signatureNote")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("formTest.signatureNote")
        case .section:
            EmptyView()
        }
    }

    private var footer: some View {
        FormTestFooter(title: "formTest.continue", identifier: "formTest.continue") { run.goOn(locale: locale) }
    }

    // MARK: - Words

    private var typed: Binding<String> {
        Binding { run.text(of: question) } set: { run.write($0, for: question) }
    }

    private var position: String {
        let number = run.index + 1
        let total = run.page.questions.count
        let place = LocalizedStringResource("formPreview.position", defaultValue: "Question \(number) of \(total)")
        let need = question.isRequired
            ? LocalizedStringResource("formPreview.required") : LocalizedStringResource("formPreview.optional")
        return [place, need].map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// A number as it is written in her language, like the page's example.
    private var example: String { 1.5.formatted(.number.locale(locale)) }

    private func words(for problem: FormTestRun.Problem) -> LocalizedStringResource {
        switch problem {
        case .required:
            return LocalizedStringResource("formTest.problem.required")
        case .number:
            return LocalizedStringResource("formTest.problem.number", defaultValue: "Enter a number, like \(example).")
        }
    }
}
