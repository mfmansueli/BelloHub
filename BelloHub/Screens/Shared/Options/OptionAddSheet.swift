//
//  OptionAddSheet.swift
//  BelloHub
//

import SwiftUI

/// "+ New option" for a list of descriptive options (a technique, a product, a preference, a choice of her own field),
/// opened as a small sheet so she never leaves the visit (the kit's New option sheet, D126). As she types, the options
/// she already has are suggested as the same list with a check every option list uses (`OptionCheckList`, D163:
/// never capsules); tapping one uses it. "Add" uses the new name for this time only: a sentence about one client
/// should not become a suggestion for all (More canvas item 24, MR-C16, D297); the visit then offers "Save to
/// suggestions" under the word, once.
/// The same name with other spaces or letter case is the existing option, never a second one (`OptionNameRules`).
struct OptionAddSheet: View {
    let title: Text
    /// What she already has in this list, offered as she types.
    let existing: [String]
    /// The name to use, and whether to save it for reuse (always false here: the caller offers it once).
    let onAdd: (String, Bool) -> Void

    @State private var text = ""
    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        // The kit's sheet (D126): ✕ and "New option" at the top, the list's name over the field, one "Add" at the
        // bottom.
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                field
                suggestions
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .pinnedHeader {
            SheetHeader(title: "optionAdd.chip", closeLabel: "common.cancel", closeIdentifier: "optionAdd.cancel") {
                dismiss()
            }
        }
        .sheetPrimaryAction(
            Text("optionAdd.add"), identifier: "optionAdd.confirm", isEnabled: OptionNameRules.isValid(text),
            action: confirm
        )
        .background(Palette.bg)
        .fitsSheetToContent()
        .onAppear { isFocused = true }
    }

    // MARK: - Parts

    /// The list's name labels the field; it can be long in any language, so it wraps.
    private var field: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            title
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            TextField(text: $text, prompt: Text.prompt("optionAdd.prompt")) { title }
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(confirm)
                .padding(.horizontal, Spacing.md)
                .frame(minHeight: 52)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .fieldBorder(
                    focused: isFocused, error: false,
                    in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
                )
                .accessibilityIdentifier("optionAdd.field")
        }
    }

    @ViewBuilder
    private var suggestions: some View {
        let found = OptionNameRules.suggestions(for: text, in: existing)
        if !found.isEmpty {
            // Nothing here is chosen yet: a tap uses the option and closes the sheet.
            OptionCheckList(
                title: title, options: found, isSelected: { _ in false },
                identifier: { "optionAdd.suggestion.\($0)" }, onTap: { use($0, save: false) }, showsTitle: false
            )
        }
    }

    // MARK: - Actions

    private func confirm() {
        guard OptionNameRules.isValid(text) else { return }
        if let same = OptionNameRules.match(text, in: existing) {
            use(same, save: false)
        } else {
            use(OptionNameRules.normalized(text), save: false)
        }
    }

    private func use(_ name: String, save: Bool) {
        onAdd(name, save)
        dismiss()
    }
}
