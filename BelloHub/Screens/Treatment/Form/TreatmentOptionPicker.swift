//
//  TreatmentOptionPicker.swift
//  BelloHub
//

import SwiftUI

/// One choice of the visit form made on its own screen (D108): a row with the field's name and what is chosen (the
/// option, "A + B", or a count once the names no longer fit one glance) that pushes `TreatmentOptionList`. Used for
/// the products she used, her template's choices past `TreatmentChoiceLayout.chipLimit` and the quick answers under
/// a written field. The field's name and its options are text she wrote, shown as they are.
struct TreatmentOptionPicker: View {
    let title: String
    let options: [String]
    let selection: ChoiceSelection<String>
    /// The row's identifier; the list's rows are `<listPrefix>.<index>`.
    let identifier: String
    let listPrefix: String
    var addTitle: LocalizedStringKey = "treatmentFlow.choice.new"
    var addSheetTitle: Text?
    var onAdd: ((String, Bool) -> Void)?
    /// Who keeps her own options, for the list's Edit and Delete; nil offers neither.
    var editing: TreatmentOptionEditing?
    /// The value once three or more are chosen ("3 options").
    var count: (Int) -> LocalizedStringResource = { count in
        LocalizedStringResource("treatmentFlow.choice.count", defaultValue: "\(count) options")
    }

    @Environment(\.locale) private var locale

    /// Her own field name as a resource, for the row and the list's title, which take one.
    static func titleResource(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("treatmentFlow.choice.fieldName", defaultValue: "\(name)")
    }

    private var noneText: String {
        LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
    }

    private var summary: String? {
        switch selection {
        case .single(let binding):
            return binding.wrappedValue
        case .multiple(let binding):
            let chosen = options.filter { binding.wrappedValue.contains($0) }
            return ChoiceSummary.make(chosen).text(locale: locale, count: count)
        }
    }

    private var isSingle: Bool {
        if case .single = selection { return true }
        return false
    }

    var body: some View {
        ChoiceLink(
            title: Self.titleResource(title),
            value: summary,
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: identifier
        ) {
            TreatmentOptionList(
                title: title, options: options, selection: selection, idPrefix: listPrefix,
                noneTitle: isSingle ? noneText : nil, addTitle: addTitle, addSheetTitle: addSheetTitle, onAdd: onAdd,
                editing: editing
            )
        }
        .belloCard(cornerRadius: Radius.tile)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var chosen: Set<String> = ["Serum A"]
    NavigationStack {
        TreatmentOptionPicker(
            title: "Products used", options: ["Serum A", "Mask", "Peel"], selection: .multiple($chosen),
            identifier: "preview.products", listPrefix: "preview.product"
        )
        .padding()
    }
}
#endif
