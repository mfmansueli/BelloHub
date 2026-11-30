//
//  FormPreviewSheet.swift
//  BelloHub
//

import SwiftUI

/// "View as client" (FORMS-A): the form as the web page shows it, built from the public projection (PublicForm), so
/// what is never published (values, indicators, ranges, results) cannot show here either. Nothing is sent.
struct FormPreviewSheet: View {
    let form: PublicForm
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                StatusLine(text: Text("formPreview.note"), icon: .info)
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(verbatim: form.title)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    if !form.details.isEmpty {
                        Text(verbatim: form.details).font(Typography.body).foregroundStyle(Palette.ink2)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                if form.questions.isEmpty {
                    Text("formPreview.empty")
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("formPreview.empty")
                }
                ForEach(Array(form.questions.enumerated()), id: \.element.id) { index, question in
                    card(question, number: index + 1)
                }
                StatusLine(text: Text("formPreview.footer"), icon: .lock)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            SheetHeader(title: "formPreview.title", closeLabel: "common.close", closeIdentifier: "formPreview.close") {
                dismiss()
            }
            .padding(.bottom, Spacing.sm)
            .background(Palette.bg)
        }
        .background(Palette.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("formPreview.sheet")
    }

    // MARK: - Parts

    private func card(_ question: PublicForm.Question, number: Int) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Text(position(number, required: question.isRequired))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            Text(verbatim: question.text)
                .font(Typography.subtitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            answers(question)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formPreview.question.\(number)")
    }

    @ViewBuilder
    private func answers(_ question: PublicForm.Question) -> some View {
        switch question.kind {
        case .text, .number:
            Text(question.kind == .text ? placeholderText : placeholderNumber)
                .font(Typography.body)
                .foregroundStyle(Palette.ink2)
                .padding(.horizontal, Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget + Spacing.sm, alignment: .leading)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .fieldBorder(focused: false)
        case .singleChoice, .multipleChoice, .yesNo:
            VStack(spacing: Spacing.sm) {
                ForEach(question.options, id: \.id) { option in
                    HStack(spacing: Spacing.row) {
                        Image(icon: question.kind == .multipleChoice ? .checkbox : .radio)
                            .font(Typography.body)
                            .foregroundStyle(Palette.ink2)
                            .accessibilityHidden(true)
                        Text(verbatim: FormsWording.optionText(id: option.id, text: option.text, locale: locale))
                            .font(Typography.body)
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.row)
                    .frame(minHeight: Spacing.touchTarget + Spacing.sm)
                    .fieldBorder(focused: false)
                }
            }
        }
    }

    /// Keys, not Strings: a ternary of literals would be a String and show the key itself.
    private var placeholderText: LocalizedStringKey { "formPreview.textPlaceholder" }
    private var placeholderNumber: LocalizedStringKey { "formPreview.numberPlaceholder" }

    private func position(_ number: Int, required: Bool) -> String {
        let total = form.questions.count
        let place = LocalizedStringResource("formPreview.position", defaultValue: "Question \(number) of \(total)")
        let need = required
            ? LocalizedStringResource("formPreview.required") : LocalizedStringResource("formPreview.optional")
        return [place, need].map { $0.resolved(in: locale) }.joined(separator: " · ")
    }
}
