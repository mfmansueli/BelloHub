//
//  TagEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet for one tag: "New tag" (name and color, "Add tag") or an existing tag (rename, recolor, delete). Opens as
/// a native sheet. The name is checked while she types by the same rule that decides on save (`TagRules`), so a name
/// that is taken or too long says so under the field instead of failing after the tap.
struct TagEditorSheet: View {
    let mode: TagEditorMode
    let viewModel: TagsViewModel

    @State private var name: String
    @State private var color: TagColor
    /// The name and color as the sheet opened, so Cancel asks before dropping what changed (SET-14, S64).
    private let initialName: String
    private let initialColor: TagColor
    @State private var isSaving = false
    @State private var pendingDeletion: Tag?
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool

    init(mode: TagEditorMode, viewModel: TagsViewModel) {
        self.mode = mode
        self.viewModel = viewModel
        let name = mode.tag?.name ?? ""
        let color = mode.tag.map { TagColor(token: $0.colorToken) } ?? viewModel.suggestedColor
        initialName = name
        initialColor = color
        _name = State(initialValue: name)
        _color = State(initialValue: color)
    }

    private var hasChanges: Bool { name != initialName || color != initialColor }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message)
                    }
                    BelloTextField(
                        title: "tags.editor.name", text: $name, prompt: "tags.editor.namePrompt",
                        errorMessage: nameError, identifier: "tagEditor.nameField"
                    )
                    .focused($isFocused)
                    colorChoice
                    if let tag = mode.tag { deleteButton(for: tag) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(mode.tag == nil ? "tags.editor.addTitle" : "tags.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { if hasChanges { asksDiscard = true } else { dismiss() } } label: { Text("common.cancel") }
                        .accessibilityIdentifier("tagEditor.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
            .onSubmit { if canSave { save() } }
            .onAppear { isFocused = mode.tag == nil }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // Large, like every other editor sheet: a new tag opens with the keyboard up, which covered the colors at the
        // medium height, and there iOS 26 drew the sheet as an inset card whose frames came at 96 % of their size,
        // so the audit read the field's error and the long color names ("Verde-sálvia") as clipped (Full run
        // 2026-11-27).
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .discardChangesDialog(
            isPresented: $asksDiscard, hasChanges: hasChanges, identifier: "tagEditor.discardButton",
            onDiscard: { dismiss() }
        )
        .tagDeletionDialog(
            $pendingDeletion, clientCount: viewModel.clientCount(for:), onConfirm: delete
        )
    }

    // MARK: - Parts

    /// Four buttons, one per semantic color. A system `ColorPicker` offers any color; a tag may only use the four of
    /// the palette (stored as tokens, with measured contrast), so the choice is built from them.
    private var colorChoice: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("tags.editor.color").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FittingGrid {
                ForEach(TagColor.allCases) { option in
                    colorButton(option)
                }
            }
        }
    }

    private func colorButton(_ option: TagColor) -> some View {
        let isSelected = option == color
        let shape = RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
        return Button { color = option } label: {
            HStack(spacing: Spacing.row) {
                TagDot(color: option, size: 24)
                Text(spoken: option.name, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                // Kept in place when off: a choice never changes the button's width, so the grid stays put.
                Image(icon: .check)
                    .iconFont(13, weight: .bold)
                    .foregroundStyle(Palette.onAction)
                    .iconFrame(28)
                    .background(Palette.action, in: Circle())
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(isSelected ? Palette.surface : Palette.sunken, in: shape)
            .overlay { if isSelected { shape.strokeBorder(Palette.selectionInk, lineWidth: 1.5) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("tagEditor.color.\(option.token)")
    }

    private func deleteButton(for tag: Tag) -> some View {
        Button { pendingDeletion = tag } label: { Text("tags.editor.delete") }
            .buttonStyle(.belloDestructive)
            .padding(.top, Spacing.sm)
            .accessibilityIdentifier("tagEditor.deleteButton")
    }

    private var saveButton: some View {
        Button(action: save) {
            if isSaving {
                ProgressView()
            } else {
                Text(mode.tag == nil ? "tags.editor.add" : "tags.editor.save")
            }
        }
        .buttonStyle(.belloPrimary)
        .disabled(!canSave || isSaving)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("tagEditor.saveButton")
    }

    // MARK: - Rules

    private var check: TagNameCheck { viewModel.checkName(name, editing: mode.tag?.id) }

    private var canSave: Bool { check.acceptedName != nil }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        switch check {
        case .duplicate: "tags.error.duplicate"
        case .tooLong: "tags.error.tooLong"
        case .empty, .accepted: nil
        }
    }

    // MARK: - Actions

    private func save() {
        guard canSave, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.save(name: name, color: color, editing: mode.tag)
            isSaving = false
            if saved { dismiss() }
        }
    }

    private func delete(_ tag: Tag) {
        Task {
            if await viewModel.delete(tag) { dismiss() }
        }
    }
}

#Preview {
    let profile = ProfileService(vault: VaultService(repository: nil))
    return TagEditorSheet(mode: .add, viewModel: TagsViewModel(profile: profile, clients: nil))
}
