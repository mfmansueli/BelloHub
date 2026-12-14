//
//  BuiltInThingSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet of one of the app's own things with words (MR-C5, C8, C11, C13; D293): allergies, sensitivities,
/// preferences, recurring requests, the reaction, the aftercare. The preview on top, then one card of locked rows
/// (MR-C5): the name (the app brings it), On the record (always), and for an allergy In Important to know (always: a
/// noted allergy never leaves it), then its one list of suggestions with the archived ones at the end. Save in the
/// corner, dimmed until something changed; a failed save keeps the sheet open with what she did and says so in one
/// notice with Try again (MR-C14).
struct BuiltInThingSheet: View {
    let thing: BuiltInThing
    let viewModel: RecordTemplateViewModel

    @State private var active: [String]
    @State private var archived: [String]
    @State private var usage: [String: Int] = [:]
    @State private var isSaving = false
    @State private var failure: String?
    private let initialActive: [String]
    private let initialArchived: [String]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(thing: BuiltInThing, viewModel: RecordTemplateViewModel) {
        self.thing = thing
        self.viewModel = viewModel
        let active = viewModel.suggestions(of: thing)
        let archived = viewModel.archivedSuggestions(of: thing)
        initialActive = active
        initialArchived = archived
        _active = State(initialValue: active)
        _archived = State(initialValue: archived)
    }

    /// The field sheet's (`FieldEditorSheet.clearInsets`): a sliver at the sides and room above. With no room above, a
    /// section's first line sat under the list's rounded corner, which clipped its first letter (MR-C5: "Na ficha",
    /// "Nome").
    private static let rowInsets = FieldEditorSheet.clearInsets

    private var name: String { thing.name.resolved(in: locale) }
    private var hasChanges: Bool { active != initialActive || archived != initialArchived }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ThingPreview(name: name, words: active)
                        .listRowBackground(Color.clear)
                        .listRowInsets(Self.rowInsets)
                }
                lockedRows
                SuggestionsSection(name: name, active: $active, archived: $archived, usage: usage)
                if viewModel.canRestore(thing) {
                    Section {
                        Button { restore() } label: { Text("recordTemplate.answers.restore") }
                            .buttonStyle(.belloSecondary)
                            .disabled(isSaving)
                            .listRowBackground(Color.clear)
                            .listRowInsets(Self.rowInsets)
                            .accessibilityIdentifier("recordTemplate.answers.restore")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(Spacing.sm)
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .navigationTitle(Text(verbatim: name))
            .navigationBarTitleDisplayMode(.inline)
            .failureNotice(failure, identifier: "fieldEditor.failure", retry: save)
            .editorToolbar(hasChanges: hasChanges, canSave: !isSaving, idPrefix: "fieldEditor", onSave: save)
            .task {
                usage = await viewModel.usage(of: active + archived, in: .builtIn(thing))
            }
        }
        .presentationDetents([.large])
    }

    /// What the app fixes, as rows with a lock (MR-C5): the name, On the record, and In Important to know.
    private var lockedRows: some View {
        Section {
            LockedValueRow(
                label: Text("fieldEditor.name"), value: Text(verbatim: name), hint: Text("fieldEditor.locked.hint"),
                identifier: "fieldEditor.catalogName"
            )
            LockedValueRow(
                label: Text("fieldEditor.group.onRecord"), value: Text("fieldEditor.locked.always"),
                hint: Text("fieldEditor.locked.hint"), identifier: "fieldEditor.alwaysOnRecord"
            )
            if thing.isAlwaysImportant {
                LockedValueRow(
                    label: Text("fieldEditor.locked.inImportant"), value: Text("fieldEditor.locked.always"),
                    hint: Text("fieldEditor.locked.hint"), identifier: "fieldEditor.alwaysImportant"
                )
            }
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .listRowSeparatorTint(Palette.hairline)
    }

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        failure = nil
        Task {
            let saved = await viewModel.saveSuggestions(of: thing, active: active, archived: archived)
            isSaving = false
            if saved { dismiss() } else { failure = Self.failureText }
        }
    }

    private func restore() {
        isSaving = true
        failure = nil
        Task {
            let restored = await viewModel.restoreSuggestions(of: thing)
            isSaving = false
            if restored { dismiss() } else { failure = Self.failureText }
        }
    }

    /// MR-C14: What to record saves on this iPhone, so the line names the storage, never the connection.
    static var failureText: String {
        String(interface: LocalizedStringResource("recordField.error.save"))
    }
}
