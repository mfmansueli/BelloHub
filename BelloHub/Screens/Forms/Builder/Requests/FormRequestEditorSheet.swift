//
//  FormRequestEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// A photo or file request (D188, canvas formularios-fotos item 1): what to ask for as a big serif title edited in
/// place, the suggestions of her profession as chips, then for photos what they are for (the app's three: Before,
/// Progress, After), how many, whether it is required and whether the page shows photo tips; for files how many and
/// whether it is required, with what the page takes. The line at the end says where the photos or the files land in the
/// record. The same native `List` and bar as the question editor, so both read as one tool.
struct FormRequestEditorSheet: View {
    let number: Int?
    /// What the count may be, once the rest of the form is counted (`FormRequestLimits`).
    let counts: ClosedRange<Int>
    let suggestions: FormRequestSuggestions
    let onChange: (CustomFormQuestion) -> Void
    let onSave: (CustomFormQuestion) -> Void
    /// Nil for a new request.
    let onDelete: (() -> Void)?

    @State private var question: CustomFormQuestion
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var removal: RemovalRequest<CustomFormQuestion>?
    private let original: CustomFormQuestion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        edit: FormBuilderViewModel.QuestionEdit, counts: ClosedRange<Int>, suggestions: FormRequestSuggestions,
        onChange: @escaping (CustomFormQuestion) -> Void, onSave: @escaping (CustomFormQuestion) -> Void,
        onDelete: (() -> Void)?
    ) {
        number = edit.number
        self.counts = counts
        self.suggestions = suggestions
        self.onChange = onChange
        self.onSave = onSave
        self.onDelete = onDelete
        _question = State(initialValue: FormRequestRules.normalized(edit.question))
        original = edit.original
    }

    /// The purposes in the order the camera offers them.
    private static let purposes: [PhotoKind] = [.before, .progress, .after]
    private static let clearInsets = EdgeInsets(top: Spacing.lg, leading: 0, bottom: Spacing.lg, trailing: 0)

    private var isPhoto: Bool { question.kind == .photoRequest }
    private var hasChanges: Bool { CustomFormRules.cleaned(question) != CustomFormRules.cleaned(original) }
    private var hasNoText: Bool { showsIssue && CustomFormRules.issue(of: question) == .noText }

    private var title: Text {
        Text(isPhoto ? FormItemKind.photos.title : FormItemKind.files.title)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    text
                        .listRowBackground(Color.clear)
                        .listRowInsets(Self.clearInsets)
                }
                suggestionsSection
                if isPhoto { purposeSection }
                Section {
                    countRow
                    required
                    if isPhoto { tips }
                } footer: {
                    hint(landing)
                }
                if onDelete != nil {
                    Section {
                        deleteButton
                            .listRowBackground(Color.clear)
                            .listRowInsets(Self.clearInsets)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(Spacing.sm)
            .contentMargins(.top, 0, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onClientMist(nil)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .accessibilityIdentifier("formRequest.sheet")
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        .onChange(of: question) { _, changed in onChange(changed) }
    }

    // MARK: - Parts

    /// What to photograph, or what file to ask for: the words the client reads as the step's title.
    private var text: some View {
        InlineTitleField(
            text: $question.text,
            label: Text(isPhoto ? LocalizedStringKey("formRequest.photos.field") : "formRequest.files.field"),
            prompt: Text(isPhoto ? LocalizedStringKey("formRequest.photos.prompt") : "formRequest.files.prompt"),
            errorMessage: hasNoText ? Text(FormsWording.issue(.noText)) : nil,
            identifier: "formRequest.textField"
        )
    }

    /// Her profession's suggestions: a tap fills the words (and, for photos, how many). She can always type her own.
    @ViewBuilder
    private var suggestionsSection: some View {
        let chips = chips
        if !chips.isEmpty {
            Section {
                FlowLayout(spacing: Spacing.xs, lineSpacing: Spacing.xs) {
                    ForEach(chips, id: \.key) { chip in
                        Button(action: chip.apply) { Text(verbatim: chip.title) }
                            .buttonStyle(.belloChip(selected: CustomFormRules.trimmed(question.text) == chip.title))
                            .accessibilityIdentifier("formRequest.suggestion.\(chip.key)")
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            } header: {
                FieldHeader("formRequest.suggestions")
                    .textCase(nil)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
            }
        }
    }

    private struct Chip {
        let key: String
        let title: String
        let apply: () -> Void
    }

    private var chips: [Chip] {
        if isPhoto {
            return suggestions.photoPresets.map { preset in
                Chip(key: preset.key, title: preset.title) { apply(preset) }
            }
        }
        return suggestions.fileSuggestions.map { suggestion in
            Chip(key: suggestion.key, title: suggestion.title) {
                question = FormRequestLimits.applying(suggestion, to: question)
            }
        }
    }

    private func apply(_ preset: ProfessionPhotoPreset) {
        var updated = FormRequestLimits.applying(preset, to: question, in: [])
        // The preset's count, within what this request may ask for in this form.
        updated.photo?.count = FormRequestRules.clamped(preset.count, to: counts)
        question = updated
    }

    /// What the photos are for: they land in the visit with this purpose.
    private var purposeSection: some View {
        Section {
            SegmentedChoiceRow(
                title: LocalizedStringResource("formRequest.purpose"), selection: purpose, options: Self.purposes,
                label: { $0.title.resolved(in: locale) }, identifier: "formRequest.purpose", titleStyle: .header,
                placement: .listRow
            )
            .listRowBackground(Palette.surface)
        } header: {
            FieldHeader("formRequest.purpose")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
        }
    }

    private var countRow: some View {
        StepperRow(
            value: count, range: counts, identifier: "formRequest.count", spokenValue: Text(countWords)
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(isPhoto ? LocalizedStringKey("formRequest.photos.count") : "formRequest.files.count")
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                Text(countWords)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
        }
        .frame(minHeight: Spacing.touchTarget)
        .listRowBackground(Palette.surface)
    }

    private var required: some View {
        ToggleRow(
            title: LocalizedStringResource("formQuestion.required").resolved(in: locale),
            isOn: $question.isRequired, identifier: "formRequest.required"
        )
        .accessibilityHint(Text("formQuestion.required.hint"))
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
    }

    private var tips: some View {
        ToggleRow(
            title: LocalizedStringResource("formRequest.tips").resolved(in: locale),
            subtitle: LocalizedStringResource("formRequest.tips.detail").resolved(in: locale),
            isOn: showsTips, identifier: "formRequest.tips"
        )
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
    }

    private var deleteButton: some View {
        Button { removal = .delete(original) } label: { Text("formRequest.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("formRequest.delete")
            .removalDialog(
                $removal, title: { _, _ in Text("formRequest.delete.confirm") },
                identifier: "formRequest.deleteConfirm",
                onConfirm: { _, _ in
                    onDelete?()
                    dismiss()
                }
            )
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { if hasChanges { asksDiscard = true } else { dismiss() } }
                .accessibilityIdentifier("formRequest.close")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "formRequest.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("formRequest.done"), action: save)
                .accessibilityIdentifier("formRequest.save")
        }
    }

    private func hint(_ text: LocalizedStringResource) -> some View {
        Text(text)
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("formRequest.landing")
    }

    // MARK: - Words

    private var countWords: LocalizedStringResource {
        let count = FormRequestRules.itemCount(of: question)
        return isPhoto ? FormsWording.photoCount(count) : FormsWording.fileCount(count)
    }

    /// Where the items land in the record (canvas formularios-fotos, item 4); files also say what the page takes.
    private var landing: LocalizedStringResource {
        guard isPhoto else { return LocalizedStringResource("formRequest.files.landing") }
        switch question.photo?.purpose ?? .before {
        case .before: return LocalizedStringResource("formRequest.photos.landing.before")
        case .progress: return LocalizedStringResource("formRequest.photos.landing.progress")
        case .after: return LocalizedStringResource("formRequest.photos.landing.after")
        }
    }

    // MARK: - Bindings

    private var purpose: Binding<PhotoKind> {
        Binding { question.photo?.purpose ?? .before } set: { question.photo?.purpose = $0 }
    }

    private var showsTips: Binding<Bool> {
        Binding { question.photo?.showsTips ?? true } set: { question.photo?.showsTips = $0 }
    }

    private var count: Binding<Int> {
        Binding {
            FormRequestRules.clamped(FormRequestRules.itemCount(of: question), to: counts)
        } set: { value in
            let clamped = FormRequestRules.clamped(value, to: counts)
            if isPhoto { question.photo?.count = clamped } else { question.file?.count = clamped }
        }
    }

    // MARK: - Actions

    private func save() {
        guard CustomFormRules.issue(of: question) == nil else {
            showsIssue = true
            return
        }
        var cleaned = CustomFormRules.cleaned(question)
        let count = FormRequestRules.clamped(FormRequestRules.itemCount(of: cleaned), to: counts)
        if isPhoto { cleaned.photo?.count = count } else { cleaned.file?.count = count }
        onSave(cleaned)
        dismiss()
    }
}
