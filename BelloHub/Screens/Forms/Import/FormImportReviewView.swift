//
//  FormImportReviewView.swift
//  BelloHub
//

import SwiftUI

/// "Check the questions" (canvas formularios-refino 8): what was read, how much of it (C7), each question already
/// with its kind and what to check, which she changes, deletes or reorders before saving. Then it is a form like the
/// others: link, test, answers.
struct FormImportReviewView: View {
    @Bindable var viewModel: FormImportViewModel
    @State private var editing: CustomFormQuestion?
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            Section {
                Text(intro)
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formImport.review.intro")
                let parts = FormImportWording.summary(summary, locale: locale)
                if !parts.isEmpty {
                    Text(verbatim: parts)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("formImport.review.summary")
                }
                if viewModel.method == .intelligence {
                    Text("formImport.review.intelligence")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("formImport.review.intelligence")
                }
            }
            Section {
                TextField(text: $viewModel.title) { Text("formImport.review.titlePrompt") }
                    .font(Typography.bodyStrong)
                    .accessibilityIdentifier("formImport.review.title")
            } header: {
                Text("formImport.review.titleHeader")
            }
            if !viewModel.details.isEmpty {
                Section {
                    TextField(text: $viewModel.details, axis: .vertical) { Text("formImport.review.detailsPrompt") }
                        .font(Typography.body)
                        .accessibilityIdentifier("formImport.review.details")
                } header: {
                    Text("formImport.review.detailsHeader")
                }
            }
            Section {
                ForEach(Array(viewModel.questions.enumerated()), id: \.element.id) { index, item in
                    FormImportQuestionRow(
                        item: item, identifier: "formImport.review.question.\(index + 1)"
                    ) { editing = item.question }
                    .reorderActions(index: index, count: viewModel.questions.count, move: viewModel.move)
                }
                .onDelete { offsets in
                    offsets.map { viewModel.questions[$0].id }.forEach(viewModel.delete)
                }
                .onMove(perform: viewModel.move)
            } header: {
                Text("formImport.review.questions")
            }
            if !viewModel.leftOut.isEmpty {
                FormImportLeftOutSection(leftOut: viewModel.leftOut)
            }
            Section {
                FooterNote(text: "formImport.privacy")
                    .accessibilityIdentifier("formImport.review.privacy")
            }
            .listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("formImport.review.title"))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) { saveBar }
        .belloSheet(item: $editing) { question in
            FormImportQuestionSheet(question: question, onSave: viewModel.update) {
                viewModel.delete(question.id)
            }
        }
    }

    private var summary: FormImportSummary { FormImportSummary(viewModel.questions) }

    /// "We read 4 questions from your form…" (its full words live in the string catalog, with its plural forms): the
    /// document's own questions, so she can compare with her paper (C7).
    private var intro: LocalizedStringResource {
        let count = summary.questions
        return LocalizedStringResource(
            "formImport.review.intro",
            defaultValue: "We read \(count) questions from your form. Change anything before saving."
        )
    }

    private var saveBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if let message = viewModel.errorMessage {
                    Text(verbatim: message)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.coralText)
                        .accessibilityIdentifier("formImport.review.error")
                }
                Button { viewModel.saveQuestions() } label: { Text("formImport.review.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    .disabled(!viewModel.canSaveQuestions && !viewModel.isSaving)
                    .accessibilityIdentifier("formImport.review.saveButton")
            }
        }
    }
}
