//
//  SuggestionsSection.swift
//  BelloHub
//

import SwiftUI

/// "Suggestions" in a thing's sheet (MR-C4, C8, C10, C11, C13): one list, in her order, each word with how many
/// records use it, or "New" for one she just added. Add sits in the section's header and opens the kit's New option
/// sheet; tapping a word renames it (the before → after sheet, `SuggestionEditSheet`); a swipe archives it, and the
/// long press offers rename, archive, delete and the order. The archived words wait at the end with Restore. The rows
/// are her draft until she taps Save in the corner; records keep the words they were written with.
struct SuggestionsSection: View {
    /// The thing's name, for the rename sheet's field.
    let name: String
    @Binding var active: [String]
    @Binding var archived: [String]
    /// "Used on N records", per word; a word missing here shows no count (not counted yet, or new).
    let usage: [String: Int]
    /// The longest word the thing takes.
    var maxLength = OptionNameRules.maxLength

    @State private var initial: Set<String> = []
    @State private var isAdding = false
    @State private var renaming: String?
    @Environment(\.locale) private var locale

    var body: some View {
        Section {
            if active.isEmpty {
                Text("fieldEditor.suggestions.empty")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .listRowBackground(Color.clear)
                    .accessibilityIdentifier("fieldEditor.suggestions.empty")
            }
            ForEach(Array(active.enumerated()), id: \.element) { index, word in
                row(word)
                    // D363: Edit, and Archive where the list's remove is (Delete waits in Archived and the menu).
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        archiveButton(word)
                        editButton(word)
                    }
                    .reorderActions(index: index, count: active.count, move: move) {
                        editButton(word)
                        archiveButton(word)
                        deleteButton(word)
                    }
            }
        } header: {
            SectionHeader(
                // Read "Suggestions, 11", not " · " (W8 audit).
                title: Text(spoken: LocalizedStringResource(
                    "fieldEditor.suggestions.header", defaultValue: "Suggestions · \(active.count)"
                ), locale: locale),
                trailing: .action(Text("common.add"), identifier: "fieldEditor.suggestions.addButton") {
                    isAdding = true
                },
                placement: .inline
            )
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
            // On the header, one view: on a Section, a List applies them to every row and the sheet glitched.
            .onAppear { if initial.isEmpty { initial = Set(active + archived) } }
            // The kit's New option sheet (D126): it offers the words she has as she types.
            .belloSheet(isPresented: $isAdding) {
                OptionAddSheet(title: Text(verbatim: name), existing: active + archived) { word, _ in add(word) }
            }
            .belloSheet(item: Binding(
                get: { renaming.map(RenamedWord.init) }, set: { renaming = $0?.word }
            )) { item in
                SuggestionEditSheet(listName: name, answer: item.word, uses: usage[item.word], countsClients: false) {
                    rename(item.word, to: $0)
                }
            }
        }
        if !archived.isEmpty { archivedSection }
    }

    // MARK: - Parts

    private var archivedSection: some View {
        Section {
            ForEach(archived, id: \.self) { word in
                LineWithAction(action: .button(
                    Text("forms.action.restore"), identifier: "fieldEditor.suggestion.restore.\(word)",
                    perform: { restore(word) }
                )) {
                    wordLabel(word)
                }
                .padding(.vertical, Spacing.xs)
                .listRowBackground(Palette.surface)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteButton(word) }
            }
        } header: {
            SectionHeader(
                title: Text(LocalizedStringResource(
                    "fieldEditor.archived.header", defaultValue: "Archived · \(archived.count)"
                )),
                placement: .inline
            )
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
        } footer: {
            Text("fieldEditor.archived.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private func row(_ word: String) -> some View {
        Button { renaming = word } label: {
            wordLabel(word)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .accessibilityIdentifier("fieldEditor.suggestion.\(word)")
    }

    @ViewBuilder
    private func wordLabel(_ word: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: word).font(Typography.body).foregroundStyle(Palette.ink)
            if !initial.contains(word), !initial.isEmpty {
                LabelBadge(text: Text("fieldEditor.suggestion.new"))
            } else if let uses = usage[word] {
                Text(verbatim: SuggestionEditSheet.usageText(uses, countsClients: false, locale: locale))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
        }
    }

    private func editButton(_ word: String) -> some View {
        SwipeEditButton(identifier: "fieldEditor.editSuggestion.\(word)") { renaming = word }
    }

    private func archiveButton(_ word: String) -> some View {
        Button { archive(word) } label: {
            Label { Text("removal.archive") } icon: { Image(icon: .archive) }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("fieldEditor.suggestion.archive.\(word)")
    }

    private func deleteButton(_ word: String) -> some View {
        Button(role: .destructive) { delete(word) } label: {
            Label { Text("removal.delete") } icon: { Image(icon: .trash) }
        }
        .tint(SwipePalette.destructive)
        .accessibilityIdentifier("fieldEditor.suggestion.delete.\(word)")
    }

    // MARK: - Changes (the draft only; Save writes)

    private func add(_ typed: String) {
        let word = OnboardingRules.cleaned(typed)
        guard !word.isEmpty, word.count <= maxLength else { return }
        if let archivedMatch = OptionNameRules.match(word, in: archived) {
            restore(archivedMatch)
        } else if OptionNameRules.match(word, in: active) == nil {
            active.append(word)
        }
    }

    private func rename(_ word: String, to name: String) -> Bool {
        let cleaned = OnboardingRules.cleaned(name)
        guard !cleaned.isEmpty, cleaned.count <= maxLength,
              OptionNameRules.match(cleaned, in: (active + archived).filter { $0 != word }) == nil,
              let index = active.firstIndex(of: word) else { return false }
        active[index] = cleaned
        return true
    }

    private func move(_ source: IndexSet, _ destination: Int) {
        active.move(fromOffsets: source, toOffset: destination)
    }

    private func archive(_ word: String) {
        active.removeAll { $0 == word }
        archived.append(word)
    }

    private func restore(_ word: String) {
        archived.removeAll { $0 == word }
        active.append(word)
    }

    private func delete(_ word: String) {
        active.removeAll { $0 == word }
        archived.removeAll { $0 == word }
    }

    /// A word as the rename sheet's item.
    private struct RenamedWord: Identifiable {
        let word: String
        var id: String { word }
    }
}
