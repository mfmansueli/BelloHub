//
//  FieldEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The one sheet of a field of her template (D130, MR-C4, C8, C10, C14; D294): a new field or an existing one, about
/// the client or after the visit, the profession's or hers. "On the record it looks like this" on top, following
/// every change; the name (fixed for the profession's), how she answers (fixed once the field exists, because changing
/// it would make what saved records hold mean something else); "On the record" with its switches; then the one list of
/// suggestions with the archived words at the end (the products field lists her products first, MR-S1). Save in the
/// corner, dimmed until something changed (R2, D271); until the vault confirms, the sheet stays open with what she did
/// and a failure is one notice with Try again (MR-C14).
struct FieldEditorSheet: View {
    let mode: FieldEditorMode
    let viewModel: RecordTemplateViewModel
    /// Where a new field goes; an existing field keeps its own.
    let place: RecordFieldPlace
    /// Off from the visit form (10I): which services ask the field is set in What to record.
    var showsServices = true
    /// What happens after adding, when the door has something to say ("you return to the answer").
    var note: Text?
    /// The field as the vault now holds it, once it is saved.
    var onSaved: (RecordFieldSetting) -> Void = { _ in }

    @State private var draft: RecordFieldDraft
    private static let topID = "fieldEditor.top"
    /// The list rounds the corners of every section, also with no card behind it: a label at the very edge lost its
    /// first letter.
    /// A sliver at the sides: a grouped list clips a row to its cell's rounded shape, and at 0 the first letter of a
    /// line was cut.
    static let clearInsets = EdgeInsets(
        top: Spacing.lg, leading: Spacing.xxs, bottom: Spacing.lg, trailing: Spacing.xxs
    )

    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: RecordFieldDraft
    @State private var isSaving = false
    @State private var choosingServices = false
    @State private var pendingDeletion: RecordFieldSetting?
    @State private var usage: [String: Int] = [:]
    @State private var productEditor: ProductEditorMode?
    /// Each save that did not work brings the notice at the top back on screen.
    @State private var failedSaves = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    /// `start`: a new field already named, with its options (made from a question of a form); nil for an empty one.
    init(
        mode: FieldEditorMode, viewModel: RecordTemplateViewModel, place: RecordFieldPlace = .visit,
        showsServices: Bool = true, start: RecordFieldDraft? = nil, note: Text? = nil,
        onSaved: @escaping (RecordFieldSetting) -> Void = { _ in }
    ) {
        self.mode = mode
        self.viewModel = viewModel
        self.place = mode.field?.place ?? place
        self.showsServices = showsServices
        self.note = note
        self.onSaved = onSaved
        var opened = mode.field.map { RecordFieldDraft(editing: $0, answers: viewModel.answers(of: $0)) }
            ?? start ?? RecordFieldDraft(newIn: place)
        if let field = mode.field, FieldAnswerRules.hasAnswers(field.kind) { opened.archived = field.archivedOptions }
        initialDraft = opened
        _draft = State(initialValue: opened)
    }

    private var field: RecordFieldSetting? { mode.field }
    private var isCatalogField: Bool { field.map { !$0.isCustom } ?? false }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                List {
                    plain {
                        VStack(alignment: .leading, spacing: Spacing.lg) {
                            if field == nil { FieldPlaceNotice(place: place) }
                            notices
                            ThingPreview(
                                name: previewName, words: draft.options,
                                offersWriting: draft.kind == .text || productField
                            )
                        }
                        .id(Self.topID)
                    }
                    identity
                    if let nameError {
                        plain {
                            Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                                .accessibilityIdentifier("fieldEditor.nameError")
                        }
                    }
                    if field == nil { plain { FieldKindChoice(draft: $draft, isNew: true) } }
                    if draft.kind == .number { plain { unitField } }
                    switches
                    if productField { productsSection }
                    if FieldAnswerRules.hasAnswers(draft.kind) { options }
                    ending
                }
                .onChange(of: failedSaves) { scroll.scrollTo(Self.topID, anchor: .top) }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(Spacing.sm)
            .contentMargins(.top, 0, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(field == nil ? "fieldEditor.addTitle" : "fieldEditor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .failureNotice(viewModel.errorMessage, identifier: "fieldEditor.error", retry: save)
            .editorToolbar(
                hasChanges: draft != initialDraft || field == nil, canSave: issue == nil && !isSaving,
                idPrefix: "fieldEditor", onSave: save
            )
            .onAppear { isFocused = field == nil && initialDraft.name.isEmpty }
            .onDisappear { viewModel.dismissError() }
            .task { await loadUsage() }
            .belloSheet(item: $productEditor) { mode in
                if let products = viewModel.products { ProductEditorSheet(mode: mode, viewModel: products) }
            }
            .belloSheet(isPresented: $choosingServices) {
                FieldServicesSheet(
                    services: viewModel.servicesToChoose(chosen: draft.serviceIDs), selected: draft.serviceIDs
                ) { draft.serviceIDs = $0 }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - Parts

    @ViewBuilder
    private var notices: some View {
        if let field, issue == .notFound, viewModel.current(field.key) == nil {
            InlineNotice(style: .warning, title: "fieldEditor.error.notFound")
        }
        if issue == .limitReached {
            InlineNotice(style: .warning, title: "recordTemplate.limit")
        }
    }

    /// The name and, once the field exists, how it is answered, as rows of one card (MR-C4): her own name typed in
    /// place, the profession's with a lock (it keeps the catalog's name), and the kind with a lock.
    private var identity: some View {
        Section {
            if let field, isCatalogField {
                LockedValueRow(
                    label: Text("fieldEditor.name"), value: Text(verbatim: viewModel.name(of: field)),
                    hint: Text("fieldEditor.locked.hint"), identifier: "fieldEditor.catalogName"
                )
            } else {
                LabeledFieldRow(label: "fieldEditor.name") {
                    TextField(text: $draft.name, prompt: .prompt("fieldEditor.namePrompt")) {
                        Text("fieldEditor.name")
                    }
                    .focused($isFocused)
                    .accessibilityIdentifier("fieldEditor.nameField")
                }
            }
            if field != nil { FieldKindChoice(draft: $draft, isNew: false) }
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .listRowSeparatorTint(Palette.hairline)
    }

    /// A new field's options are typed here; a field that exists has its one list of suggestions, archived ones last.
    @ViewBuilder
    private var options: some View {
        if field == nil {
            FieldOptionsSection(answers: $draft.answers, error: answersError)
        } else {
            SuggestionsSection(
                name: previewName, active: $draft.answers,
                archived: Binding(get: { draft.archived ?? [] }, set: { draft.archived = $0 }),
                usage: usage, maxLength: FieldAnswerRules.maximumLength(of: draft.kind)
            )
            if let answersError {
                plain {
                    Text(answersError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                        .accessibilityIdentifier("fieldEditor.answersError")
                }
            }
        }
    }

    /// MR-S1: the products field's suggestions start with her products (brand and kind); Add opens New product.
    /// A product saves on its own sheet, so it is there at once.
    private var productsSection: some View {
        Section {
            ForEach(viewModel.products?.products ?? []) { product in
                ProductRow(product: product) { productEditor = .edit(product) }
                    .listRowBackground(Palette.surface)
            }
        } header: {
            SectionHeader(
                title: Text("products.title"),
                trailing: .action(Text("common.add"), identifier: "fieldEditor.products.addButton") {
                    productEditor = .add
                },
                placement: .inline
            )
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
        }
    }

    /// What the place offers: "Em uso" for a field that exists (switching off keeps what was written), and then
    /// "Importante saber" about the client, or "Necessário" and "Aparece em" on each visit.
    private var switches: some View {
        Section {
            if field != nil {
                ToggleRow(
                    title: LocalizedStringResource("fieldEditor.inUse").resolved(in: locale),
                    subtitle: LocalizedStringResource("fieldEditor.inUse.hint").resolved(in: locale),
                    isOn: $draft.isOn, identifier: "fieldEditor.inUseToggle"
                )
            }
            switch place {
            case .client:
                ToggleRow(
                    title: LocalizedStringResource("fieldEditor.important").resolved(in: locale),
                    subtitle: LocalizedStringResource("recordField.important.hint").resolved(in: locale),
                    isOn: $draft.showsInImportant, identifier: "fieldEditor.importantToggle"
                )
            case .visit:
                ToggleRow(
                    title: LocalizedStringResource("fieldEditor.requiredToFinalize").resolved(in: locale),
                    subtitle: LocalizedStringResource("recordField.required.hint").resolved(in: locale),
                    isOn: $draft.isRequired, identifier: "fieldEditor.requiredToggle"
                )
                if showsServices, !viewModel.services.isEmpty { servicesRow }
            }
        } header: {
            SectionHeader(title: Text("fieldEditor.group.onRecord"), placement: .inline)
                .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .listRowSeparatorTint(Palette.hairline)
    }

    /// "Shows in": every service, or the ones she picks.
    private var servicesRow: some View {
        Button { choosingServices = true } label: {
            ListRowContent(title: Text("fieldEditor.showsIn"), accessories: [.chevron]) {
                Text(verbatim: servicesValue)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("fieldEditor.servicesRow")
    }

    /// Restore, delete and what the door has to say.
    @ViewBuilder
    private var ending: some View {
        if let field, canRestore(field) { plain { restoreButton(for: field) } }
        if let field, field.isCustom { plain { deleteButton(for: field) } }
        if let note {
            plain {
                note.font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("fieldEditor.note")
            }
        }
    }

    /// Content of the form that is not a row of a card.
    private func plain(@ViewBuilder content: () -> some View) -> some View {
        Section {
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(Color.clear)
                .listRowInsets(Self.clearInsets)
                .listRowSeparator(.hidden)
        }
    }

    private var unitField: some View {
        BelloTextField(
            title: "fieldEditor.unit", text: $draft.unit, prompt: "fieldEditor.unitPrompt",
            errorMessage: issue == .unitTooLong ? "fieldEditor.error.unitTooLong" : nil,
            identifier: "fieldEditor.unitField"
        )
    }

    private func restoreButton(for field: RecordFieldSetting) -> some View {
        Button { restoreAnswers(field) } label: { Text("recordTemplate.answers.restore") }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("recordTemplate.answers.restore")
    }

    private func deleteButton(for field: RecordFieldSetting) -> some View {
        Button(role: .destructive) { pendingDeletion = field } label: { Text("fieldEditor.delete") }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("fieldEditor.deleteButton")
            .fieldDeletionDialog(
                $pendingDeletion, name: viewModel.name(of:), onSwitchOff: switchOff, onConfirm: delete
            )
    }
}

// MARK: - Rules and actions

extension FieldEditorSheet {
    private var servicesValue: String {
        viewModel.servicesSummary(of: draft.serviceIDs, locale: locale)
            ?? LocalizedStringResource("recordTemplate.services.all").resolved(in: locale)
    }

    private func canRestore(_ field: RecordFieldSetting) -> Bool {
        isCatalogField && viewModel.hasOwnAnswers(field) && !viewModel.catalogTags(of: field).isEmpty
    }

    private var issue: RecordFieldIssue? { viewModel.issue(in: draft, editing: field?.key, place: place) }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        switch issue {
        case .nameTooLong: "fieldEditor.error.nameTooLong"
        case .nameTaken: "fieldEditor.error.nameTaken"
        default: nil
        }
    }

    /// Shown once she has typed an option: "at least two" is the hint until then, not an accusation.
    private var answersError: LocalizedStringKey? {
        switch issue {
        case .optionTooLong: "fieldEditor.error.optionTooLong"
        case .tooManyOptions: "fieldEditor.error.tooManyOptions"
        case .tooFewOptions where !draft.options.isEmpty: "fieldEditor.error.tooFewOptions"
        default: nil
        }
    }

    /// The name the preview shows: hers as she types, the profession's for its fields.
    private var previewName: String {
        if let field, isCatalogField { return viewModel.name(of: field) }
        return OnboardingRules.cleaned(draft.name)
    }

    /// The products field of a profession lists her products first (MR-S1).
    private var productField: Bool { field.map(viewModel.isProducts) ?? false }

    /// "Used on N records" for every word of the list, once per sheet.
    private func loadUsage() async {
        guard let field, FieldAnswerRules.hasAnswers(field.kind) else { return }
        usage = await viewModel.usage(
            of: draft.answers + (draft.archived ?? []), in: .field(key: field.key, place: field.place)
        )
    }

    private func save() {
        guard issue == nil, !isSaving else { return }
        isSaving = true
        viewModel.dismissError()
        Task {
            let saved = await viewModel.saveField(draft, editing: field, place: place)
            isSaving = false
            if let saved {
                onSaved(saved)
                dismiss()
            } else {
                failedSaves += 1
            }
        }
    }

    private func restoreAnswers(_ field: RecordFieldSetting) {
        viewModel.restoreAnswers(field.key)
        dismiss()
    }

    private func switchOff(_ field: RecordFieldSetting) {
        viewModel.setField(field.key, on: false)
        dismiss()
    }

    private func delete(_ field: RecordFieldSetting) {
        Task {
            if await viewModel.deleteField(field.key) { dismiss() }
        }
    }
}
