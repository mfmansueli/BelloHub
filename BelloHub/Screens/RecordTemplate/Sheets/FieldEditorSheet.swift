//
//  FieldEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The one editor for every field of her template (D130): a new field or an existing one, on every visit or on the
/// client's record, the catalog's or hers. Name, "Tipo de resposta" (fixed once the field exists, because changing it
/// would make what saved records hold mean something else), the answers (which land in "Respostas salvas"), "Necessário
/// para finalizar" for a visit field, and "Mais opções" for the rest ("Em uso" and "Aparece em" at visits, "Mostrar em
/// Importante saber" on the record, the unit of a number, putting the profession's answers back, deleting). Everything
/// is saved together with the bottom button; what is wrong is said under its part while she types, by the same rule
/// that decides on save (`RecordTemplateEditor`).
struct FieldEditorSheet: View {
    let mode: FieldEditorMode
    let viewModel: RecordTemplateViewModel
    /// Where a new field goes; an existing field keeps its own.
    let place: RecordFieldPlace

    @State private var draft: RecordFieldDraft
    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: RecordFieldDraft
    @State private var asksDiscard = false
    @State private var isSaving = false
    @State private var showsMore = false
    @State private var choosingServices = false
    @State private var pendingDeletion: RecordFieldSetting?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    init(mode: FieldEditorMode, viewModel: RecordTemplateViewModel, place: RecordFieldPlace = .visit) {
        self.mode = mode
        self.viewModel = viewModel
        self.place = mode.field?.place ?? place
        let start = mode.field.map { RecordFieldDraft(editing: $0, answers: viewModel.answers(of: $0)) }
            ?? RecordFieldDraft(newIn: mode.field?.place ?? place)
        initialDraft = start
        _draft = State(initialValue: start)
    }

    private var field: RecordFieldSetting? { mode.field }
    private var isCatalogField: Bool { field.map { !$0.isCustom } ?? false }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.errorMessage { ErrorNotice(message: message) }
                    if issue == .notFound {
                        InlineNotice(style: .warning, title: "fieldEditor.error.notFound")
                    }
                    nameSection
                    kindChoice
                    if FieldAnswerRules.hasAnswers(draft.kind) {
                        FieldAnswersList(
                            answers: $draft.answers, error: answersError,
                            maximumLength: FieldAnswerRules.maximumLength(of: draft.kind)
                        )
                    }
                    if place == .visit {
                        ToggleRow(
                            title: LocalizedStringResource("fieldEditor.required").resolved(in: locale),
                            isOn: $draft.isRequired, identifier: "fieldEditor.requiredToggle"
                        )
                        .belloCard()
                    }
                    moreOptions
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel, action: cancel)
                        .accessibilityIdentifier("fieldEditor.cancelButton")
                        .keyboardShortcut(.cancelAction)
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "fieldEditor.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
            .onAppear { isFocused = field == nil }
            .onDisappear { viewModel.dismissError() }
            .belloSheet(isPresented: $choosingServices) {
                FieldServicesSheet(
                    fieldName: displayName, services: servicesToChoose, selected: draft.serviceIDs
                ) { draft.serviceIDs = $0 }
            }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != initialDraft)
    }

    // MARK: - Parts

    private var title: LocalizedStringKey {
        switch (place, field == nil) {
        case (.visit, true): "fieldEditor.title.newVisit"
        case (.visit, false): "fieldEditor.title.visit"
        case (.client, true): "fieldEditor.title.newClient"
        case (.client, false): "fieldEditor.title.client"
        }
    }

    /// The catalog's fields keep the catalog's name, so it is shown, not edited.
    @ViewBuilder
    private var nameSection: some View {
        if let field, isCatalogField {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("fieldEditor.name").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Text(verbatim: viewModel.name(of: field)).font(Typography.section).foregroundStyle(Palette.ink)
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
            .accessibilityIdentifier("fieldEditor.kindPicker")
            if field != nil {
                Text("fieldEditor.kind.locked").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
    }

    /// "Mais opções": what most fields never need, folded away (native disclosure).
    @ViewBuilder
    private var moreOptions: some View {
        if hasMoreOptions {
            DisclosureGroup(isExpanded: $showsMore) {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    placeOptions
                    if draft.kind == .number { unitField }
                    if let field, isCatalogField, viewModel.hasOwnAnswers(field),
                       !viewModel.catalogTags(of: field).isEmpty {
                        Button { restoreAnswers(field) } label: { Text("recordTemplate.answers.restore") }
                            .buttonStyle(.belloSecondary)
                            .accessibilityIdentifier("recordTemplate.answers.restore")
                    }
                    if let field, field.isCustom { deleteButton(for: field) }
                }
                .padding(.top, Spacing.sm)
            } label: {
                Text("fieldEditor.more").font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget, alignment: .leading)
            }
            .tint(Palette.roseText)
            .accessibilityIdentifier("fieldEditor.moreButton")
        }
    }

    private var hasMoreOptions: Bool {
        place == .client || draft.kind == .number || field != nil || !viewModel.services.isEmpty
    }

    @ViewBuilder
    private var placeOptions: some View {
        switch place {
        case .visit:
            VStack(spacing: 0) {
                ToggleRow(
                    title: LocalizedStringResource("fieldEditor.inUse").resolved(in: locale),
                    subtitle: LocalizedStringResource("fieldEditor.inUse.hint").resolved(in: locale),
                    isOn: $draft.isOn, identifier: "fieldEditor.inUseToggle"
                )
                if !viewModel.services.isEmpty {
                    Divider().overlay(Palette.hairline)
                    servicesRow
                }
            }
            .belloCard()
        case .client:
            ToggleRow(
                title: LocalizedStringResource("fieldEditor.important").resolved(in: locale),
                subtitle: LocalizedStringResource("fieldEditor.important.hint").resolved(in: locale),
                isOn: $draft.showsInImportant, identifier: "fieldEditor.importantToggle"
            )
            .belloCard()
        }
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

    private var unitField: some View {
        BelloTextField(
            title: "fieldEditor.unit", text: $draft.unit, prompt: "fieldEditor.unitPrompt",
            errorMessage: issue == .unitTooLong ? "fieldEditor.error.unitTooLong" : nil,
            identifier: "fieldEditor.unitField"
        )
    }

    private func deleteButton(for field: RecordFieldSetting) -> some View {
        Button(role: .destructive) { pendingDeletion = field } label: { Text("fieldEditor.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("fieldEditor.deleteButton")
            .fieldDeletionDialog($pendingDeletion, name: viewModel.name(of:), onConfirm: delete)
    }

    private var saveButton: some View {
        Button(action: save) {
            Text(field == nil ? "fieldEditor.add" : "fieldEditor.save")
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(isSaving)
        .disabled(issue != nil)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("fieldEditor.saveButton")
    }

}

// MARK: - Values, rules and actions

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

    // MARK: - Rules

    private var issue: RecordFieldIssue? { viewModel.issue(in: draft, editing: field?.key, place: place) }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        switch issue {
        case .nameTooLong: "fieldEditor.error.nameTooLong"
        case .nameTaken: "fieldEditor.error.nameTaken"
        default: nil
        }
    }

    /// Shown once she has typed an answer: "at least two" is the hint until then, not an accusation.
    private var answersError: LocalizedStringKey? {
        switch issue {
        case .optionTooLong: "fieldEditor.error.optionTooLong"
        case .tooManyOptions: "fieldEditor.error.tooManyOptions"
        case .tooFewOptions where !draft.options.isEmpty: "fieldEditor.error.tooFewOptions"
        default: nil
        }
    }

    // MARK: - Actions

    private func cancel() {
        if draft != initialDraft { asksDiscard = true } else { dismiss() }
    }

    private func save() {
        guard issue == nil, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.saveField(draft, editing: field, place: place)
            isSaving = false
            if saved { dismiss() }
        }
    }

    private func restoreAnswers(_ field: RecordFieldSetting) {
        viewModel.restoreAnswers(field.key)
        dismiss()
    }

    private func delete(_ field: RecordFieldSetting) {
        Task {
            if await viewModel.deleteField(field.key) { dismiss() }
        }
    }
}
