//
//  OptionChipsPicker.swift
//  BelloHub
//

import SwiftUI

/// Her options as chips under a title, one or several chosen, ending in "+ New option" (D126, the prototype's option
/// picker: Record a visit, What to remember, her record fields, a reaction). The chips wrap onto more lines and a long
/// option wraps between whole words inside its chip (`FlowLayout`); each chip is a 44 pt button with the selected trait
/// and its own identifier. "+ New option" asks for the word in the small Nova opção sheet (`OptionAddSheet`, which
/// suggests the words she already has) and hands it back with whether to keep it; where it is kept is the screen's
/// choice (`NewOption.saving(to:context:...)` keeps it in her Respostas salvas).
///
/// It is a row of buttons and not a `Picker` because the options are her own words, all visible at once.
struct OptionChipsPicker: View {
    /// "+ New option": the sheet's title, the words it suggests, whether it may keep the word, and what to do with it.
    struct NewOption {
        let sheetTitle: Text
        let existing: [String]
        var canSave = true
        let identifier: String
        /// The word, and whether she asked to keep it for next time.
        let onAdd: (String, Bool) -> Void

        /// A new word chosen at once (`onChosen`) and, when she asks, kept in her Respostas salvas list `context`.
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

    let title: Text
    let options: [String]
    let isSelected: (String) -> Bool
    var label: (String) -> String = { $0 }
    /// The accessibility identifier of one chip, such as `treatmentFlow.form.field.areas.Cheeks`.
    let identifier: (String) -> String
    let onTap: (String) -> Void
    /// "+ New option" at the end of the chips; nil hides it.
    var newOption: NewOption?
    /// False where the screen draws the name above itself (the visit form's label with "Required", VISIT-1); the
    /// chips still say what they are to VoiceOver through each screen's own label.
    var showsTitle = true

    @State private var isAdding = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsTitle {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(options, id: \.self) { option in
                    Button { onTap(option) } label: { Text(verbatim: label(option)) }
                        .buttonStyle(.belloOptionChip(selected: isSelected(option)))
                        .accessibilityAddTraits(isSelected(option) ? .isSelected : [])
                        .accessibilityIdentifier(identifier(option))
                }
                if let newOption {
                    AddOptionChip(identifier: newOption.identifier) { isAdding = true }
                }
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
}

extension OptionChipsPicker {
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

    /// Several options, kept in the picker's order.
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
    @Previewable @State var skin: String? = "Oily"
    VStack(alignment: .leading, spacing: Spacing.lg) {
        OptionChipsPicker(
            title: Text(verbatim: "Areas"), options: ["Cheeks", "Forehead", "Chin", "Neck and décolletage"],
            selection: $areas, identifier: { "preview.\($0)" },
            newOption: .init(sheetTitle: Text(verbatim: "Areas"), existing: [], identifier: "preview.add") { _, _ in }
        )
        OptionChipsPicker(
            title: Text(verbatim: "Skin type"), options: ["Dry", "Oily", "Combination"], selection: $skin,
            identifier: { "preview.\($0)" }
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
