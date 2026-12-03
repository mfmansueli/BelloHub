//
//  SavedAnswerEditSheet.swift
//  BelloHub
//

import SwiftUI

/// "Editar opção" in "Respostas salvas" (D130): rename an answer, seeing the change before saving when records already
/// use it ("Usada em 1 registro. Eles mantêm as palavras antigas."; 8L). Archive and Delete are on the list's row.
/// Records keep the words they were written with whatever she does here.
struct SavedAnswerEditSheet: View {
    let listName: String
    let answer: String
    /// How many records (or clients) use it; nil while not known.
    let uses: Int?
    let countsClients: Bool
    let onSave: (String) async -> Bool

    @State private var name: String
    @State private var isSaving = false
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        listName: String, answer: String, uses: Int?, countsClients: Bool,
        onSave: @escaping (String) async -> Bool
    ) {
        self.listName = listName
        self.answer = answer
        self.uses = uses
        self.countsClients = countsClients
        self.onSave = onSave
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
                    if hasChange { change(uses) }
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
            .sheetPrimaryAction(
                Text("fieldEditor.save"), identifier: "personalization.renameSaveButton", isLoading: isSaving,
                isEnabled: hasChange, action: save
            )
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(hasChange)
    }

    // MARK: - Parts

    /// The old words and the new (KIT-1's before → after) on every change, and, when records use the words, that
    /// those records keep them.
    private func change(_ uses: Int?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BeforeAfterView(before: answer, after: cleaned)
            if let uses, uses > 0 {
                Text(verbatim: Self.keepsText(uses, countsClients: countsClients, locale: locale))
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("savedAnswers.edit.keeps")
            }
        }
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
                "savedAnswers.edit.keeps.clients",
                defaultValue: "Used by \(uses) clients. Their records keep the old words."
            )
            : LocalizedStringResource(
                "savedAnswers.edit.keeps.records", defaultValue: "Used in \(uses) records. They keep the old words."
            )
        return resource.resolved(in: locale)
    }
}
