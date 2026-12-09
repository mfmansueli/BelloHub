//
//  FormImportHealthReviewView.swift
//  BelloHub
//

import SwiftUI

/// "Check" for a paper health form (canvas 12.1; forms plan F3c, D225): the Tipo picker, then what the health form
/// already has is only switched on ("Allergies, from line 2"), the rest becomes her own questions (12.2), the lines not
/// used are one tap from being one of hers, and "Add" adds a question. Saving makes the next version of her health form
/// (forms already answered do not change) and opens its detail (A19-detalhe).
struct FormImportHealthReviewView: View {
    @Bindable var viewModel: FormImportViewModel
    @State private var editing: CustomFormQuestion?

    var body: some View {
        List {
            FormImportKindSection(viewModel: viewModel)
            Section {
                Text("formImport.health.intro")
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formImport.health.intro")
            }
            if let health = viewModel.health {
                if !health.matches.isEmpty { matchesSection(health.matches) }
                if !health.own.isEmpty { ownSection(health.own) }
                if !health.leftOut.isEmpty {
                    FormImportLeftOutSection(leftOut: health.leftOut) { editing = viewModel.use($0) }
                }
            }
            FormImportAddRow(viewModel: viewModel) { editing = $0 }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("formImport.health.title"))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) { saveBar }
        .belloSheet(item: $editing) { question in
            FormImportQuestionSheet(question: question, kinds: FormImportQuestionSheet.healthKinds,
                                    onSave: viewModel.update) {
                viewModel.delete(question.id)
            }
        }
    }

    private func matchesSection(_ matches: [FormHealthImport.Match]) -> some View {
        Section {
            ForEach(matches) { match in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: viewModel.catalogName(for: match.key))
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    Text(FormImportWording.fromLine(match.line, source: match.source))
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("formImport.health.match.\(match.key)")
                .swipeActions {
                    Button(role: .destructive) { viewModel.unmatch(match.key) } label: {
                        Text("formImport.health.unmatch")
                    }
                }
                // The swipe's twin for VoiceOver, Switch Control and anyone who does not swipe.
                .accessibilityAction(named: Text("formImport.health.unmatch")) { viewModel.unmatch(match.key) }
                .contextMenu {
                    Button(role: .destructive) { viewModel.unmatch(match.key) } label: {
                        Text("formImport.health.unmatch")
                    }
                }
            }
        } header: {
            Text("formImport.health.matches")
        }
    }

    private func ownSection(_ own: [FormImportQuestion]) -> some View {
        Section {
            ForEach(Array(own.enumerated()), id: \.element.id) { index, item in
                FormImportQuestionRow(item: item, identifier: "formImport.health.own.\(index + 1)") {
                    editing = item.question
                }
            }
            .onDelete { offsets in
                offsets.map { own[$0].id }.forEach(viewModel.delete)
            }
        } header: {
            Text("formImport.health.own")
        }
    }

    private var saveBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if let message = viewModel.errorMessage {
                    Text(verbatim: message)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.coralText)
                        .accessibilityIdentifier("formImport.health.error")
                }
                Button { viewModel.saveHealth() } label: { Text("formImport.health.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    .disabled(!viewModel.canSaveHealth && !viewModel.isSaving)
                    .accessibilityIdentifier("formImport.health.saveButton")
            }
        }
    }
}
