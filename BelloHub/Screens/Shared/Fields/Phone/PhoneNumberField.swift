//
//  PhoneNumberField.swift
//  BelloHub
//

import SwiftUI

/// A phone number with its country, under one label: the one phone field of the app (setup, WhatsApp for clients, the
/// client form). The number formats itself as she types, in the country beside it; a number typed or pasted with its
/// own "+" keeps its country. The prompt is an example number of the country. At the accessibility text sizes the
/// country goes above the number, so neither is cut.
struct PhoneNumberField: View {
    let title: LocalizedStringResource
    @Binding var value: PhoneFieldValue
    let editor: PhoneFieldEditor
    /// First in the country list: her business country.
    let suggestedCountry: String?
    var error: LocalizedStringResource?
    /// Goes on the number field; the country control gets `<identifier>.countryMenu`, its list `.countryList` and the
    /// problem `.error`.
    let identifier: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        PhoneFieldFrame(title: title, error: error, identifier: identifier) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.sm) { parts }
            } else {
                HStack(spacing: Spacing.sm) { parts }
            }
        }
    }

    @ViewBuilder
    private var parts: some View {
        PhoneCountryButton(
            value: value, phones: editor.phones, suggestedCountry: suggestedCountry, identifier: identifier
        ) { country in
            value = editor.choosing(country, in: value)
        }
        PhoneTextBox(
            title: title, value: $value, prompt: prompt, error: error, identifier: identifier,
            composing: { editor.composing($1, in: $0) },
            edit: { editor.edited($0, by: PhoneFieldChange($1)) }
        )
    }

    private var prompt: LocalizedStringResource? {
        // Asked only for an empty field: it is a call to the engine, and this body runs on every key.
        guard value.text.isEmpty, let country = value.country,
              let example = editor.phones.example(country: country, line: .mobile) else { return nil }
        let shown = BidiIsolate.wrapLeftToRight(example)
        return LocalizedStringResource("phone.prompt.example", defaultValue: "Example: \(shown)")
    }
}

#if DEBUG
#Preview {
    @Previewable @State var value = PhoneFieldEditor(phones: JSPhoneEngine.shared).empty(in: "BR")
    PhoneNumberField(
        title: "clientForm.phone", value: $value, editor: PhoneFieldEditor(phones: JSPhoneEngine.shared),
        suggestedCountry: "BR", identifier: "preview.phone"
    )
    .padding()
    .background(Palette.bg)
}
#endif
