//
//  ConsentEditorView.swift
//  BelloHub
//

import SwiftUI

/// One of her consents by link (D188 G; canvas formularios-refino items 9 and 13): its name, her words exactly as she
/// has them (no AI, Bello Hub writes none), and how the client signs: her full name and a signature with the finger,
/// always, and a selfie at that moment as her profession allows (D191). A new one brings its words from paper with
/// "Scan paper" or "From a file" (F5a); read from paper, the words to check and the lines not copied follow the text
/// (F5c, D226). A native inset list, like a question.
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
            ConsentPaperSourceSection(viewModel: viewModel, start: $paperStart)
            textSection
            ConsentPaperFindingsSection(viewModel: viewModel)
            signingSection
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

    /// How the client signs (D191): the name and the finger signature always, the selfie by her profession's rule.
    private var signingSection: some View {
        Section {
            HStack(spacing: Spacing.row) {
                Text("consentEditor.signature")
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("consentEditor.signature.always")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 52)
            .padding(.horizontal, Spacing.md)
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets())
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("consentEditor.signature")
            ToggleRow(
                title: String(interface: LocalizedStringResource("consentEditor.selfie")),
                subtitle: String(interface: LocalizedStringResource("consentEditor.selfie.hint")),
                isOn: $viewModel.asksSelfie, identifier: "consentEditor.selfie"
            )
            .disabled(viewModel.isSelfieLocked)
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets())
        } header: {
            FieldHeader("consentEditor.signing.title")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
        } footer: {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if viewModel.isSelfieLocked {
                    footnote(Text("consentEditor.selfie.locked"))
                        .accessibilityIdentifier("consentEditor.selfieLocked")
                }
                footnote(Text("consentEditor.selfie.sealed"))
                if viewModel.makesNewVersion {
                    footnote(Text("consentEditor.newVersion"))
                        .accessibilityIdentifier("consentEditor.newVersion")
                }
                if let message = viewModel.errorMessage {
                    footnote(Text(verbatim: message), color: Palette.coralText)
                        .accessibilityIdentifier("consentEditor.error")
                }
            }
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
