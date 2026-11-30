//
//  SavedAnswerEditSheet.swift
//  BelloHub
//

import SwiftUI

/// "Editar opção" in "Respostas salvas" (D130): rename an answer, seeing the change before saving when records already
/// use it ("Usada em 1 registro. Eles mantêm as palavras antigas."), and, under "Mais opções", archive or delete it.
/// Records keep the words they were written with whatever she does here.
struct SavedAnswerEditSheet: View {
    let listName: String
    let answer: String
    /// How many records (or clients) use it; nil while not known.
    let uses: Int?
    let countsClients: Bool
    /// False when a choice field would be left with fewer than two answers.
    let canRemove: Bool
    let onSave: (String) async -> Bool
    let onArchive: () async -> Bool
    let onDelete: () async -> Bool

    @State private var name: String
    @State private var isSaving = false
    @State private var showsMore = false
    @State private var asksDelete = false
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        listName: String, answer: String, uses: Int?, countsClients: Bool, canRemove: Bool,
        onSave: @escaping (String) async -> Bool, onArchive: @escaping () async -> Bool,
        onDelete: @escaping () async -> Bool
    ) {
        self.listName = listName
        self.answer = answer
        self.uses = uses
        self.countsClients = countsClients
        self.canRemove = canRemove
        self.onSave = onSave
        self.onArchive = onArchive
        self.onDelete = onDelete
        _name = State(initialValue: answer)
    }

    private var cleaned: String { OnboardingRules.cleaned(name) }
    private var hasChange: Bool { !cleaned.isEmpty && cleaned != answer }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    BelloTextField(
                        title: LocalizedStringKey(listName), text: $name, prompt: "savedAnswers.edit.prompt",
                        identifier: "personalization.renameField"
                    )
                    if hasChange, let uses, uses > 0 { change(uses) }
                    if canRemove { moreOptions }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text("savedAnswers.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { if hasChange { asksDiscard = true } else { dismiss() } }
                        .accessibilityIdentifier("savedAnswers.edit.cancelButton")
                        .keyboardShortcut(.cancelAction)
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "savedAnswers.edit.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(hasChange)
    }

    // MARK: - Parts

    /// The old words and the new, and what happens to the records that use them.
    private func change(_ uses: Int) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("savedAnswers.edit.change").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: Spacing.sm) {
                Text(verbatim: answer).strikethrough().foregroundStyle(Palette.ink2)
                Image(icon: .forward).foregroundStyle(Palette.ink2).accessibilityHidden(true)
                Text(verbatim: cleaned).foregroundStyle(Palette.ink)
            }
            .font(Typography.body)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(spoken: LocalizedStringResource(
                "savedAnswers.edit.change.spoken", defaultValue: "From \(answer) to \(cleaned)"
            ), locale: locale))
            Text(verbatim: Self.keepsText(uses, countsClients: countsClients, locale: locale))
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("savedAnswers.edit.keeps")
        }
    }

    private var moreOptions: some View {
        DisclosureGroup(isExpanded: $showsMore) {
            VStack(spacing: Spacing.sm) {
                Button { Task { if await onArchive() { dismiss() } } } label: { Text("personalization.archive") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("savedAnswers.edit.archiveButton")
                Button(role: .destructive) { asksDelete = true } label: { Text("personalization.delete") }
                    .buttonStyle(.belloDestructive)
                    .accessibilityIdentifier("savedAnswers.edit.deleteButton")
                    .deletionDialog(
                        Binding(
                            get: { asksDelete ? SavedAnswerItem(name: answer) : nil },
                            set: { asksDelete = $0 != nil }
                        ),
                        title: { item in
                            Text(spoken: LocalizedStringResource(
                                "personalization.delete.title", defaultValue: "Delete “\(item.name)”?"
                            ), locale: locale)
                        },
                        message: { _ in Text("personalization.delete.message") },
                        confirm: DeletionConfirm(
                            title: "personalization.delete", identifier: "personalization.deleteConfirmButton"
                        ),
                        onConfirm: { _ in Task { if await onDelete() { dismiss() } } }
                    )
            }
            .padding(.top, Spacing.sm)
        } label: {
            Text("fieldEditor.more").font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget, alignment: .leading)
        }
        .tint(Palette.roseText)
        .accessibilityIdentifier("savedAnswers.edit.moreButton")
    }

    private var saveButton: some View {
        Button(action: save) { Text("fieldEditor.save") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isSaving)
            .disabled(!hasChange)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .accessibilityIdentifier("personalization.renameSaveButton")
    }

    private func save() {
        guard hasChange, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await onSave(cleaned)
            isSaving = false
            if saved { dismiss() }
        }
    }

    // MARK: - Texts

    /// "Usada em 2 registros" (or "Usada por 2 clientes"); "Ainda não usada" at zero.
    static func usageText(_ uses: Int, countsClients: Bool, locale: Locale) -> String {
        if uses == 0 { return LocalizedStringResource("savedAnswers.usage.none").resolved(in: locale) }
        let resource: LocalizedStringResource = countsClients
            ? LocalizedStringResource("savedAnswers.usage.clients", defaultValue: "Used by \(uses) clients")
            : LocalizedStringResource("savedAnswers.usage.records", defaultValue: "Used in \(uses) records")
        return resource.resolved(in: locale)
    }

    /// "Usada em 1 registro. Eles mantêm as palavras antigas."
    static func keepsText(_ uses: Int, countsClients: Bool, locale: Locale) -> String {
        let resource: LocalizedStringResource = countsClients
            ? LocalizedStringResource(
                "savedAnswers.edit.keeps.clients", defaultValue: "Used by \(uses) clients. They keep the old words."
            )
            : LocalizedStringResource(
                "savedAnswers.edit.keeps.records", defaultValue: "Used in \(uses) records. They keep the old words."
            )
        return resource.resolved(in: locale)
    }
}
