//
//  FormQuestionClientPreview.swift
//  BelloHub
//

import SwiftUI

/// "How the client sees it" (D188, B4; canvas formularios-refino item 4): the question as her page shows it, small,
/// under the editor, changing while she writes. The answers are drawn, never answerable: it is a picture of the page.
struct FormQuestionClientPreview: View {
    let question: CustomFormQuestion
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            words
            answer
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.bg, in: RoundedRectangle(cornerRadius: Radius.option, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formQuestion.preview")
    }

    // MARK: - Parts

    @ViewBuilder
    private var words: some View {
        let text = CustomFormRules.trimmed(question.text)
        if text.isEmpty {
            Text("formQuestion.field.text.prompt")
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink2)
        } else {
            Text(verbatim: text)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var answer: some View {
        switch question.kind {
        case .text:
            field("formPreview.textPlaceholder")
        case .number:
            field("formPreview.numberPlaceholder")
        case .singleChoice, .multipleChoice, .yesNo:
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(options, id: \.id) { option in
                    HStack(spacing: Spacing.sm) {
                        ChoiceMark(kind: question.kind == .multipleChoice ? .any : .one, isOn: false, size: 18)
                        Text(verbatim: option.words)
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink)
                    }
                }
            }
        case .section:
            EmptyView()
        case .signature:
            field("formPreview.signaturePlaceholder")
        case .photoRequest, .fileRequest:
            Text(verbatim: FormsWording.requestSummary(question, locale: locale))
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        }
    }

    private func field(_ prompt: LocalizedStringKey) -> some View {
        Text(prompt)
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.sm)
            .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
    }

    private struct Option {
        let id: UUID
        let words: String
    }

    /// Her answers as she wrote them so far; an empty one shows the place it takes.
    private var options: [Option] {
        question.options.map { option in
            let words = FormsWording.optionText(id: option.id, text: option.text, locale: locale)
            return Option(id: option.id, words: words.isEmpty ? "…" : words)
        }
    }
}
