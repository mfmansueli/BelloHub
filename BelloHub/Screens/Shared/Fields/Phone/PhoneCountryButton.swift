//
//  PhoneCountryButton.swift
//  BelloHub
//

import SwiftUI

/// The country of a phone field: its flag and code, opening the list of every country. A code that several countries
/// share and the number does not settle shows alone, with no country name (D155).
struct PhoneCountryButton: View {
    let value: PhoneFieldValue
    let phones: any PhoneParsing
    let suggestedCountry: String?
    /// The number field's.
    let identifier: String
    let onChoose: (String) -> Void

    @State private var showsList = false
    @Environment(\.locale) private var locale

    var body: some View {
        Button { showsList = true } label: {
            HStack(spacing: Spacing.xs) {
                if let country = value.country, value.callingCode != nil {
                    Text(verbatim: CountryFlag.emoji(country)).font(Typography.body)
                }
                code.font(Typography.bodyStrong).fixedSize()
                Image(icon: .chevronDown).iconFont(11, weight: .semibold)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: PhoneTextBox.height)
            .background(Palette.sunken, in: shape)
            .fieldBorder(focused: false, in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text("onb.signIn.countryCode"))
        .accessibilityValue(spokenValue)
        .accessibilityIdentifier("\(identifier).countryMenu")
        .belloSheet(isPresented: $showsList) {
            PhoneCountrySheet(
                countries: phones.countries(), selected: value.country, suggested: suggestedCountry,
                idPrefix: "\(identifier).countryList", onChoose: onChoose
            )
        }
    }

    private var code: Text {
        guard let code = value.callingCode else { return Text("phone.country.title") }
        return Text(verbatim: BidiIsolate.wrapLeftToRight("+\(code)"))
    }

    private var spokenValue: Text {
        let name = value.country.map { PhoneCountryChoices.name(of: $0, locale: locale) }
        let parts = [name, value.callingCode.map { "+\($0)" }].compactMap(\.self)
        return parts.isEmpty ? Text("phone.country.none") : Text(verbatim: parts.joined(separator: " "))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
