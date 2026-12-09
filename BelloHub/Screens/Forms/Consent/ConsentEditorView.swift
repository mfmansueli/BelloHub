//
//  ConsentEditorView.swift
//  BelloHub
//

import SwiftUI

/// One of her consents by link (D188 G; canvas formularios-refino items 9 and 13, F5a, F5b): its name, her words
/// exactly as she has them (no AI, Bello Hub writes none) or her own document shown page by page (D227), and how the
/// client signs (`ConsentSigningSection`). A new one brings its words from paper with "Scan paper" or "From a file"
/// (F5a); read from paper, the words to check and the lines not copied follow the text (F5c, D226). Saving a new
/// version of a signed consent asks first (A24a, D228). A native inset list, like a question.
struct ConsentEditorView: View {
    @State private var viewModel: ConsentEditorViewModel
    @State private var asksDiscard = false
    @State private var paperStart: FormImportStart?
    @Environment(\.dismiss) private var dismiss
    /// Called with the saved version before the sheet closes (the send sheet comes back with it chosen).
    private let onSaved: ((CustomForm) -> Void)?

    init(viewModel: @autoclosure () -> ConsentEditorViewModel, onSaved: ((CustomForm) -> Void)? = nil) {
        _viewModel = State(initialValue: viewModel())
        self.onSaved = onSaved
    }

    var body: some View {
        List {
            Section {
                titleField
                    .listRowBackground(Color.clear)
                    .listRowInsets(Self.clearInsets)
            }
            modeSection
            if viewModel.mode == .text {
                ConsentPaperSourceSection(viewModel: viewModel, start: $paperStart)
                textSection
                ConsentPaperFindingsSection(viewModel: viewModel)
            } else {
                ConsentDocumentSection(viewModel: viewModel)
            }
            ConsentSigningSection(viewModel: viewModel)
            if let version = viewModel.versionCode { versionSection(version) }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(Spacing.sm)
        .contentMargins(.top, 0, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .onClientMist(nil)
        .navigationTitle(Text(viewModel.isNew ? "consentEditor.title.new" : "consentEditor.title.edit"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .interactiveDismissDisabled(viewModel.hasChanges)
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet() }
        .formImportSourcePicker(start: $paperStart, onPick: viewModel.readPaper)
        .fileImporter(
            isPresented: $viewModel.showsFileImporter, allowedContentTypes: viewModel.documentTypes,
            onCompletion: viewModel.attach
        )
        .belloSheet(isPresented: $viewModel.showsPages) {
            ConsentPagesSheet(pages: viewModel.attachment?.pages ?? [], load: viewModel.pageData)
        }
        .belloSheet(item: $viewModel.newVersionAsk) { ask in
            ConsentNewVersionSheet(ask: ask) { again in
                Task {
                    guard let saved = await viewModel.saveAsync(asksSignedAgain: again) else { return }
                    onSaved?(saved)
                    dismiss()
                }
            }
        }
        .task { await viewModel.load() }
        .accessibilityIdentifier("consentEditor.list")
    }

    // MARK: - Parts

    private static let clearInsets = EdgeInsets(top: Spacing.lg, leading: 0, bottom: Spacing.lg, trailing: 0)

    private var titleField: some View {
        InlineTitleField(
            text: $viewModel.title, label: Text("consentEditor.field.title"),
            prompt: Text("consentEditor.field.title.prompt"), font: Typography.screenTitle, showsRule: false,
            errorMessage: viewModel.hasTitleIssue ? Text("formBuilder.issue.noTitle") : nil,
            identifier: "consentEditor.titleField", startsFocused: viewModel.isNew && viewModel.title.isEmpty
        )
    }

    /// Her words, as she pasted or typed them. They are kept as they are; only the line breaks and the spaces around
    /// the whole are tidied once, so the code of the text stays the same on every iPhone.
    private var textSection: some View {
        Section {
            TextEditor(text: $viewModel.text)
                .font(Typography.callout)
                .frame(minHeight: 240)
                .listRowBackground(Palette.surface)
                .accessibilityLabel(Text("consentEditor.field.text"))
                .accessibilityIdentifier("consentEditor.textField")
        } header: {
            FieldHeader("consentEditor.field.text")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
        } footer: {
            if let issue = viewModel.textIssue, let words = FormsWording.formIssue(issue) {
                footnote(Text(words), color: Palette.coralText)
                    .accessibilityIdentifier("consentEditor.textIssue")
            } else {
                footnote(Text("consentEditor.text.hint"))
            }
        }
    }

    /// Her words or her document (F5a, F5b, D227).
    private var modeSection: some View {
        Section {
            SegmentedChoiceRow(
                title: "consentEditor.mode", selection: $viewModel.mode, options: ConsentContentMode.allCases,
                label: { String(interface: $0.title) }, identifier: "consentEditor.mode", titleStyle: .menuOnly
            )
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
        }
    }

    private func versionSection(_ version: (version: Int, code: String)) -> some View {
        Section {
            Text(LocalizedStringResource(
                "consentEditor.version", defaultValue: "Version \(version.version) · text code \(version.code)"
            ))
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            .accessibilityIdentifier("consentEditor.version")
        }
    }

    private func footnote(_ text: Text, color: Color = Palette.ink2) -> some View {
        text
            .font(Typography.footnote)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { if viewModel.hasChanges { asksDiscard = true } else { dismiss() } }
                .accessibilityIdentifier("consentEditor.close")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "consentEditor.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("formBuilder.save")) {
                Task {
                    guard let saved = await viewModel.saveAsync() else { return }
                    onSaved?(saved)
                    dismiss()
                }
            }
            .disabled(viewModel.isSaving)
            .accessibilityIdentifier("consentEditor.save")
        }
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    let forms = FormsService(repository: repository)
    return NavigationStack {
        ConsentEditorView(viewModel: ConsentEditorViewModel(
            form: ConsentEditorRules.blank(now: Date(), rule: .suggested), rule: .suggested, forms: forms
        ))
    }
    .environment(forms)
}
#endif
