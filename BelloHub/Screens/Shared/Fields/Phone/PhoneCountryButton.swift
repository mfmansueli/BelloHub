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
    @Environment(\.typographyLegibilityWeight) private var legibilityWeight

    var body: some View {
        Button { showsList = true } label: {
            HStack(spacing: Spacing.xs) {
                code.fixedSize()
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

    /// The flag and the code as one text ("🇺🇸 +1"), read "+1". The system exposes the texts inside a button to
    /// accessibility on their own, even a hidden one, and a flag alone would be read by its emoji name; the button's
    /// value already names the country. The code is isolated so "+1" keeps its order in Arabic, and read without the
    /// marks.
    private var code: Text {
        let strong = Typography.bodyStrong.font(legibilityWeight: legibilityWeight)
        guard let code = value.callingCode else { return Text("phone.country.title").font(strong) }
        var shown = AttributedString(BidiIsolate.wrapLeftToRight("+\(code)"))
        shown.font = strong
        if let country = value.country {
            var flag = AttributedString("\(CountryFlag.emoji(country)) ")
            flag.font = Typography.body.font(legibilityWeight: legibilityWeight)
            shown = flag + shown
        }
        return Text(shown).accessibilityLabel(Text(verbatim: "+\(code)"))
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
