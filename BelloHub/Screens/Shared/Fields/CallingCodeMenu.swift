//
//  CallingCodeMenu.swift
//  BelloHub
//

import SwiftUI

/// The country calling code next to a phone field: shows "+55" and opens a menu of the countries the product knows,
/// each with its flag, name and code. Only the hidden phone sign-in uses it; every other phone field is
/// `PhoneNumberField`, whose list has every country.
struct CallingCodeMenu: View {
    @Binding var region: RegionPreset
    let regions: [RegionPreset]
    var fill = Palette.surface
    var identifier = "signIn.countryMenu"
    /// The height of the field beside it.
    var height: CGFloat = 56
    @Environment(\.locale) private var locale

    var body: some View {
        Menu {
            Picker(selection: $region) {
                ForEach(regions) { preset in
                    Text(verbatim: "\(CountryFlag.emoji(preset.code))  \(name(of: preset.code))  "
                        + "+\(preset.callingCode)")
                        .tag(preset)
                }
            } label: { Text("onb.signIn.countryCode") }
        } label: {
            HStack(spacing: Spacing.xs) {
                Text(verbatim: "+\(region.callingCode)").font(Typography.bodyStrong)
                Image(icon: .chevronDown).iconFont(11, weight: .semibold)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: height)
            .background(fill, in: shape)
            .fieldBorder(focused: false, in: shape)
        }
        .accessibilityLabel(Text("onb.signIn.countryCode"))
        .accessibilityValue(Text(verbatim: "\(name(of: region.code)) +\(region.callingCode)"))
        .accessibilityIdentifier(identifier)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }

    private func name(of code: String) -> String {
        locale.localizedString(forRegionCode: code) ?? code
    }
}
