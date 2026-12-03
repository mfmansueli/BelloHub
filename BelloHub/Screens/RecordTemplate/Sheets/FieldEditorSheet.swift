//
//  FieldEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The one editor for every field of her template (D130): a new field or an existing one, about the client or on each
/// visit, the catalog's or hers. The place is said at the top and fixed by the door she came through, never asked
/// (boards 8E, 8F, 7C, 10I, 14G are this sheet). Name, "Tipo de resposta" (fixed once the field exists, because
/// changing it would make what saved records hold mean something else), the options (which land in "Opções salvas"),
/// and the switches of its place. Everything is saved at once; until the write is confirmed the sheet stays open with
/// what she typed (R01), and closing it with something typed asks first.
struct FieldEditorSheet: View {
    let mode: FieldEditorMode
    let viewModel: RecordTemplateViewModel
    /// Where a new field goes; an existing field keeps its own.
    let place: RecordFieldPlace
    /// What happens after adding, when the door has something to say ("you return to the answer").
    var note: Text?
    /// The field as the vault now holds it, once it is saved.
    var onSaved: (RecordFieldSetting) -> Void = { _ in }

    @State private var draft: RecordFieldDraft
    private static let topID = "fieldEditor.top"
    /// The list rounds the corners of every section, also with no card behind it: a label at the very edge lost its
    /// first letter.
    private static let clearInsets = EdgeInsets(top: Spacing.lg, leading: 0, bottom: Spacing.lg, trailing: 0)

    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: RecordFieldDraft
    @State private var asksDiscard = false
    @State private var isSaving = false
    @State private var choosingServices = false
    @State private var pendingDeletion: RecordFieldSetting?
    /// Each save that did not work brings the notice at the top back on screen.
    @State private var failedSaves = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    /// `start`: a new field already named, with its options (made from a question of a form); nil for an empty one.
    init(
        mode: FieldEditorMode, viewModel: RecordTemplateViewModel, place: RecordFieldPlace = .visit,
        start: RecordFieldDraft? = nil, note: Text? = nil, onSaved: @escaping (RecordFieldSetting) -> Void = { _ in }
    ) {
        self.mode = mode
        self.viewModel = viewModel
        self.place = mode.field?.place ?? place
        self.note = note
        self.onSaved = onSaved
        let opened = mode.field.map { RecordFieldDraft(editing: $0, answers: viewModel.answers(of: $0)) }
            ?? start ?? RecordFieldDraft(newIn: place)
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
                            FieldPlaceNotice(place: place)
                            notices
                            nameSection
                            kindChoice
                        }
                        .id(Self.topID)
                    }
                    if FieldAnswerRules.hasAnswers(draft.kind) {
                        FieldOptionsSection(answers: $draft.answers, error: answersError)
                    }
                    if draft.kind == .number { plain { unitField } }
                    switches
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
            .toolbar { toolbar }
            .onAppear { isFocused = field == nil && initialDraft.name.isEmpty }
            .onDisappear { viewModel.dismissError() }
            .belloSheet(isPresented: $choosingServices) {
                FieldServicesSheet(
                    fieldName: displayName, services: servicesToChoose, selected: draft.serviceIDs
                ) { draft.serviceIDs = $0 }
            }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != initialDraft || isSaving)
    }

    // MARK: - Parts

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel, action: cancel)
                .disabled(isSaving)
                .accessibilityIdentifier("fieldEditor.cancelButton")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "fieldEditor.discardButton", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            SheetConfirmButton(
                title: Text(field == nil ? "fieldEditor.add" : "fieldEditor.save"),
                busyTitle: Text("clientRecord.fillField.saving"), isBusy: isSaving, isEnabled: issue == nil,
                identifier: "fieldEditor.saveButton", action: save
            )
        }
    }

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "clientProfile.error.retry", action: save)
                .accessibilityIdentifier("fieldEditor.error")
        }
        if let field, issue == .notFound, viewModel.current(field.key) == nil {
            InlineNotice(style: .warning, title: "fieldEditor.error.notFound")
        }
        if issue == .limitReached {
            InlineNotice(style: .warning, title: "recordTemplate.limit")
        }
    }

    /// The catalog's fields keep the catalog's name, so it is shown, not edited.
    @ViewBuilder
    private var nameSection: some View {
        if let field, isCatalogField {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("fieldEditor.name").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Text(verbatim: viewModel.name(of: field)).font(Typography.emphasis).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("fieldEditor.catalogName")
            }
            .accessibilityElement(children: .combine)
        } else {
            BelloTextField(
                title: "fieldEditor.name", text: $draft.name, prompt: "fieldEditor.namePrompt",
                errorMessage: nameError, identifier: "fieldEditor.nameField"
            )
            .focused($isFocused)
        }
    }

    /// "Tipo de resposta" as chips: all five stay visible, so she sees the choice at once (a menu hid them). Once the
    /// field exists only its own kind shows as chosen and the others are dimmed, with the note why.
    private var kindChoice: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("fieldEditor.kind").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FlowLayout {
                ForEach(RecordFieldKind.allCases) { kind in
                    Button { draft.choose(kind) } label: { Text(spoken: kind.title, locale: locale) }
                        .buttonStyle(.belloChip(selected: draft.kind == kind))
                        .disabled(field != nil && draft.kind != kind)
                        .accessibilityAddTraits(draft.kind == kind ? .isSelected : [])
                        .accessibilityIdentifier("fieldEditor.kind.\(kind.rawValue)")
                }
            }
            // `.contain` keeps each chip's own identifier: on a plain container the id would replace theirs.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("fieldEditor.kindPicker")
            if field != nil {
                Text("fieldEditor.kind.locked").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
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
                    title: LocalizedStringResource("fieldEditor.required").resolved(in: locale),
                    subtitle: LocalizedStringResource("recordField.required.hint").resolved(in: locale),
                    isOn: $draft.isRequired, identifier: "fieldEditor.requiredToggle"
                )
                if !viewModel.services.isEmpty { servicesRow }
            }
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .listRowSeparatorTint(Palette.hairline)
    }

    /// "Aparece em": every service, or the ones she picks.
    private var servicesRow: some View {
        Button { choosingServices = true } label: {
            ListRowContent(title: Text("recordTemplate.services.title"), accessories: [.chevron]) {
                Text(verbatim: servicesValue)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("fieldEditor.deleteButton")
            .fieldDeletionDialog(
                $pendingDeletion, name: viewModel.name(of:), onSwitchOff: switchOff, onConfirm: delete
            )
    }
}

// MARK: - Rules and actions

extension FieldEditorSheet {
    private var displayName: String {
        if let field, isCatalogField { return viewModel.name(of: field) }
        return OnboardingRules.cleaned(draft.name)
    }

    private var servicesToChoose: [Service] {
        viewModel.services + viewModel.switchedOffServices.filter { draft.serviceIDs.contains($0.id) }
    }

    private var servicesValue: String {
        let known = viewModel.services + viewModel.switchedOffServices
        let names = draft.serviceIDs.compactMap { id in known.first { $0.id == id }?.name }
        guard !names.isEmpty else {
            return LocalizedStringResource("recordTemplate.services.all").resolved(in: locale)
        }
        return names.formatted(.list(type: .and, width: .short).locale(locale))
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

    private func cancel() {
        if draft != initialDraft { asksDiscard = true } else { dismiss() }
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
