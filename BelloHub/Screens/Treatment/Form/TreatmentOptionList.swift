//
//  TreatmentOptionList.swift
//  BelloHub
//

import SwiftUI

/// The list "All options" of a visit-form field pushes (D108, D163): her options with check marks, search once they
/// are many, and "New …" first, which opens the same "+ Add" sheet the chips use (`OptionAddSheet`). What she adds
/// there is applied once the sheet has gone, so a single choice returns to the form after it instead of racing the
/// sheet's own dismissal; it comes back already chosen, saved for next time when she kept "Save to reuse". Rows keep
/// the flow's glove size (`Spacing.gloveTarget`, F2-15).
///
/// Her own options (`editing`: her products, saved words, her template's answers and choices) offer Edit and Delete,
/// by swipe and long press, where each is kept (`TreatmentOptionActions`, owner 2026-11-28); a deleted one leaves
/// this visit's answer. Her profession's suggestions offer neither.
struct TreatmentOptionList: View {
    let title: String
    let options: [String]
    let selection: ChoiceSelection<String>
    let idPrefix: String
    /// The row that clears a single choice; nil for several.
    var noneTitle: String?
    var addTitle: LocalizedStringResource = "treatmentFlow.choice.new"
    /// The title of the add sheet ("Add to Areas").
    var addSheetTitle: Text?
    /// The name she added and whether to save it for reuse; nil leaves out "New …" (the review's edit).
    var onAdd: ((String, Bool) -> Void)?
    /// Who keeps her own options, for Edit and Delete; nil offers neither (the review's edit).
    var editing: TreatmentOptionEditing?

    @State private var isAdding = false
    @State private var pending: Pending?
    @State private var editTarget: TreatmentOptionTarget?
    @State private var deleteTarget: TreatmentOptionTarget?

    /// What the add sheet answered, applied when it has closed.
    private struct Pending {
        let name: String
        let save: Bool
    }

    /// Her own field name as a resource, for the list's title, which takes one.
    static func titleResource(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("treatmentFlow.choice.fieldName", defaultValue: "\(name)")
    }

    var body: some View {
        ChoiceListView(
            title: Self.titleResource(title),
            options: options.map { ChoiceOption(id: $0, title: $0, isEditable: editing?.target($0) != nil) },
            selection: selection,
            idPrefix: idPrefix,
            noneTitle: noneTitle,
            addTitle: onAdd == nil ? nil : addTitle,
            onAdd: onAdd == nil ? nil : { isAdding = true },
            onEdit: { name in editTarget = editing?.target(name) },
            onDelete: { name in deleteTarget = editing?.target(name) }
        )
        .environment(\.defaultMinListRowHeight, Spacing.gloveTarget)
        .belloSheet(isPresented: $isAdding, onDismiss: applyPending) {
            OptionAddSheet(title: addSheetTitle ?? Text(verbatim: title), existing: options) { name, save in
                pending = Pending(name: name, save: save)
            }
        }
        .modifier(TreatmentOptionActions(editing: editing, editTarget: $editTarget, deleteTarget: $deleteTarget))
    }

    private func applyPending() {
        guard let pending else { return }
        self.pending = nil
        onAdd?(pending.name, pending.save)
    }
}
