//
//  OptionAddSheet.swift
//  BelloHub
//

import SwiftUI

/// "+ New option" for a list of descriptive options (a technique, a product, a preference, a choice of her own field),
/// opened as a small sheet so she never leaves the visit (the kit's New option sheet, D126). As she types, the options
/// she already has are suggested; tapping one uses it. "Add" uses the new name at once, kept for next time in her saved
/// answers unless she turns "Keep for next time" off.
/// The same name with other spaces or letter case is the existing option, never a second one (`OptionNameRules`).
struct OptionAddSheet: View {
    let title: Text
    /// What she already has in this list, offered as she types.
    let existing: [String]
    /// False when the list cannot keep new options (the choice is then hidden).
    var canSave = true
    /// The name to use, and whether to save it for reuse.
    let onAdd: (String, Bool) -> Void

    @State private var text = ""
    @State private var saveForReuse = true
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
                if canSave, newName != nil { keep }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            SheetHeader(title: "optionAdd.chip", closeLabel: "common.cancel", closeIdentifier: "optionAdd.cancel") {
                dismiss()
            }
            .padding(.bottom, Spacing.sm)
            .background(Palette.bg)
        }
        .sheetPrimaryAction(
            Text("optionAdd.add"), identifier: "optionAdd.confirm", isEnabled: OptionNameRules.isValid(text),
            action: confirm
        )
        .background(Palette.bg)
        .onAppear { isFocused = true }
        .presentationDetents([.medium, .large])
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
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(found, id: \.self) { name in
                    Button { use(name, save: false) } label: { Text(verbatim: name) }
                        .buttonStyle(.belloChip(selected: false))
                        .accessibilityIdentifier("optionAdd.suggestion.\(name)")
                }
            }
        }
    }

    /// "Keep for next time · Stays in Saved answers", on by default.
    private var keep: some View {
        ToggleRow(
            title: LocalizedStringResource("optionAdd.keep").resolved(in: locale),
            subtitle: LocalizedStringResource("optionAdd.keep.detail").resolved(in: locale),
            isOn: $saveForReuse, identifier: "optionAdd.keepSwitch"
        )
        .belloCard()
    }

    // MARK: - Actions

    /// The typed name when it is new; nil when empty or already in the list (then its suggestion is the way).
    private var newName: String? {
        let cleaned = OptionNameRules.normalized(text)
        guard OptionNameRules.isValid(cleaned), OptionNameRules.match(cleaned, in: existing) == nil else { return nil }
        return cleaned
    }

    private func confirm() {
        guard OptionNameRules.isValid(text) else { return }
        if let same = OptionNameRules.match(text, in: existing) {
            use(same, save: false)
        } else {
            use(OptionNameRules.normalized(text), save: canSave && saveForReuse)
        }
    }

    private func use(_ name: String, save: Bool) {
        onAdd(name, save)
        dismiss()
    }
}
