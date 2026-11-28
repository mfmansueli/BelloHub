//
//  TreatmentOptionList.swift
//  BelloHub
//

import SwiftUI

/// The list a visit-form choice row pushes (D108): her options with check marks, search once they are many, and
/// "New …" first, which opens the same "+ Add" sheet the chips use (`OptionAddSheet`). What she adds there is
/// applied once the sheet has gone, so a single choice returns to the form after it instead of racing the sheet's own
/// dismissal; it comes back already chosen, saved for next time when she kept "Save to reuse". Rows keep the flow's
/// glove size (`Spacing.gloveTarget`, F2-15).
struct TreatmentOptionList: View {
    let title: String
    let options: [String]
    let selection: ChoiceSelection<String>
    let idPrefix: String
    /// The row that clears a single choice; nil for several.
    var noneTitle: String?
    var addTitle: LocalizedStringKey = "treatmentFlow.choice.new"
    /// The title of the add sheet ("Add to Areas").
    var addSheetTitle: Text?
    /// The name she added and whether to save it for reuse; nil leaves out "New …" (the review's edit).
    var onAdd: ((String, Bool) -> Void)?

    @State private var isAdding = false
    @State private var pending: Pending?

    /// What the add sheet answered, applied when it has closed.
    private struct Pending {
        let name: String
        let save: Bool
    }

    var body: some View {
        ChoiceListView(
            title: TreatmentOptionPicker.titleResource(title),
            options: options.map { ChoiceOption(id: $0, title: $0) },
            selection: selection,
            idPrefix: idPrefix,
            noneTitle: noneTitle,
            addTitle: onAdd == nil ? nil : addTitle,
            onAdd: onAdd == nil ? nil : { isAdding = true }
        )
        .environment(\.defaultMinListRowHeight, Spacing.gloveTarget)
        .sheet(isPresented: $isAdding, onDismiss: applyPending) {
            OptionAddSheet(title: addSheetTitle ?? Text(verbatim: title), existing: options) { name, save in
                pending = Pending(name: name, save: save)
            }
        }
    }

    private func applyPending() {
        guard let pending else { return }
        self.pending = nil
        onAdd?(pending.name, pending.save)
    }
}
