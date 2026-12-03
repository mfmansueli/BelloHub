//
//  OptionCheckList.swift
//  BelloHub
//

import SwiftUI

/// Her options as a list with a check, one or several chosen, ending in "New option" (D163, R3): the visit form, the
/// dictation review, a reaction, a correction, What to remember, her record fields. It replaced the chips: a list reads
/// from top to bottom, every option as tall as a finger, in every language. "New option" asks for the word in the small
/// sheet (`OptionAddSheet`, which suggests the words she already has) and hands it back with whether to keep it; where
/// it is kept is the screen's choice (`NewOption.saving(to:context:...)` keeps it in her saved answers).
///
/// It is not a `Picker` in a `List`, because it opens inside a page that already scrolls; a list of many options shows
/// the first ones and "All options", the pushed native list with search and swipe (`seeAll`).
struct OptionCheckList: View {
    /// "New option": the sheet's title, the words it suggests, whether it may keep the word, and what to do with it.
    struct NewOption {
        let sheetTitle: Text
        let existing: [String]
        var canSave = true
        let identifier: String
        /// The word, and whether she asked to keep it for next time.
        let onAdd: (String, Bool) -> Void

        /// A new word chosen at once (`onChosen`) and, when she asks, kept in her saved answers list `context`.
        /// Keeping it is best effort: the word is already on this record, so a failed save only means she types it
        /// again next time.
        @MainActor
        static func saving(
            to store: any SavedOptionStoring, context: OptionContext, sheetTitle: Text, identifier: String,
            onChosen: @escaping (String) -> Void
        ) -> NewOption {
            NewOption(
                sheetTitle: sheetTitle, existing: store.names(in: context), identifier: identifier
            ) { name, keep in
                onChosen(name)
                guard keep else { return }
                Task { _ = try? await store.add(name, to: context) }
            }
        }
    }

    /// What a long press on an option offers (D137). The screen says which options are hers to manage and runs the
    /// kit's rename (before and after, when the option is in use) and removal flows; More, Saved answers stays the
    /// place that manages whole lists.
    struct Manage {
        var canManage: (String) -> Bool = { _ in true }
        let onRename: (String) -> Void
        let onDelete: (String) -> Void
    }

    let title: Text
    let options: [String]
    let isSelected: (String) -> Bool
    var label: (String) -> String = { $0 }
    /// The accessibility identifier of one option, such as `treatmentFlow.form.field.areas.Cheeks`.
    let identifier: (String) -> String
    let onTap: (String) -> Void
    /// Rename and Delete of an option from her lists (D137), on a long press and as VoiceOver actions; a tap still
    /// chooses. Nil, or an option `canManage` refuses, offers none.
    var manage: Manage?
    /// "New option" at the end of the list; nil hides it.
    var newOption: NewOption?
    /// False where the screen draws the name above itself; the options still say what they are to VoiceOver through
    /// the screen's own label.
    var showsTitle = true
    /// False inside a card that already pads its content (the open field of the line).
    var isCard = true
    /// What a chosen option asks for under its words (a product's amount); nil for none.
    var detail: ((String) -> AnyView?)?

    @State private var isAdding = false
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isOnMist) private var isOnMist

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsTitle {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if isCard {
                list
                    .padding(.horizontal, Spacing.md)
                    .belloCard()
                    // A card is its own surface: what she can tap on it keeps the accent of every card.
                    .environment(\.isOnMist, false)
            } else {
                list
            }
        }
        .belloSheet(isPresented: $isAdding) {
            if let newOption {
                OptionAddSheet(
                    title: newOption.sheetTitle, existing: newOption.existing, canSave: newOption.canSave,
                    onAdd: newOption.onAdd
                )
            }
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { index, option in
                if index > 0 { divider }
                row(option)
            }
            if let newOption {
                if !options.isEmpty { divider }
                OptionActionRow(title: Text("optionAdd.chip"), icon: .plus, identifier: newOption.identifier) {
                    isAdding = true
                }
            }
        }
    }

    private var divider: some View {
        Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
    }

    private func row(_ option: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            managed(
                OptionCheckRow(title: label(option), isOn: isSelected(option)) { onTap(option) }
                    .accessibilityIdentifier(identifier(option)),
                option: option
            )
            if isSelected(option), let detail = detail?(option) { detail }
        }
    }

    /// The row with Rename and Delete from the list on a long press and as VoiceOver actions, when she may manage it.
    @ViewBuilder
    private func managed(_ row: some View, option: String) -> some View {
        if let manage, manage.canManage(option) {
            row
                .contextMenu {
                    Button { manage.onRename(option) } label: {
                        Label { Text("personalization.rename") } icon: { Image(icon: .pencil) }
                    }
                    .accessibilityIdentifier("optionChips.renameButton")
                    Button(role: .destructive) { manage.onDelete(option) } label: {
                        Label { Text("optionChips.deleteFromList") } icon: { Image(icon: .trash) }
                    }
                    .accessibilityIdentifier("optionChips.deleteButton")
                }
                // The screens ask "Delete …?" from the row whose key is the option's name (anchor: .removalRow):
                // without this mark no option carried the question, so Delete from the long-press menu did nothing
                // (owner, 2026-11-30, on the iPhone).
                .confirmationRow(option)
                .accessibilityAction(named: Text("personalization.rename")) { manage.onRename(option) }
                .accessibilityAction(named: Text("optionChips.deleteFromList")) { manage.onDelete(option) }
        } else {
            row
        }
    }
}

extension OptionCheckList {
    /// One option or none: tapping the chosen one clears it.
    init(
        title: Text, options: [String], selection: Binding<String?>, label: @escaping (String) -> String = { $0 },
        identifier: @escaping (String) -> String, newOption: NewOption? = nil
    ) {
        self.init(
            title: title, options: options, isSelected: { selection.wrappedValue == $0 }, label: label,
            identifier: identifier,
            onTap: { selection.wrappedValue = OptionChipsRules.tappedSingle($0, current: selection.wrappedValue) },
            newOption: newOption
        )
    }

    /// Several options, kept in the list's order.
    init(
        title: Text, options: [String], selection: Binding<[String]>, label: @escaping (String) -> String = { $0 },
        identifier: @escaping (String) -> String, newOption: NewOption? = nil
    ) {
        self.init(
            title: title, options: options, isSelected: { selection.wrappedValue.contains($0) }, label: label,
            identifier: identifier,
            onTap: {
                selection.wrappedValue = OptionChipsRules.tappedMultiple($0, in: selection.wrappedValue, order: options)
            },
            newOption: newOption
        )
    }
}

#if DEBUG
#Preview {
    @Previewable @State var areas = ["Cheeks"]
    OptionCheckList(
        title: Text(verbatim: "Areas"), options: ["Forehead", "Cheeks", "Chin"], selection: $areas,
        identifier: { "preview.\($0)" },
        newOption: .init(sheetTitle: Text(verbatim: "Areas"), existing: [], identifier: "preview.add") { _, _ in }
    )
    .padding()
    .background(Palette.bg)
}
#endif
