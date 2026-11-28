//
//  PhoneNumberField.swift
//  BelloHub
//

import SwiftUI

/// A phone number with its country calling code: the code menu ("+55") beside the number, under one label, as
/// `BelloTextField` draws a field (52 pt, `sunken`, the shared border). The number she types is read in the chosen
/// country (`PhoneNormalizer`), and a number typed with its own "+" wins. "WhatsApp for clients" uses it in the setup
/// and in Booking page (D115), so the field is the same in both.
struct PhoneNumberField: View {
    let title: LocalizedStringKey
    @Binding var region: RegionPreset
    let regions: [RegionPreset]
    @Binding var number: String
    var prompt: LocalizedStringKey?
    var errorMessage: LocalizedStringKey?
    /// Goes on the number field; the code menu gets `<identifier>.countryMenu`.
    let identifier: String

    @FocusState private var isFocused: Bool

    /// `BelloTextField`'s height, for the menu and the number alike.
    private static let height: CGFloat = 52

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
            HStack(spacing: Spacing.sm) {
                CallingCodeMenu(
                    region: $region, regions: regions, fill: Palette.sunken, identifier: "\(identifier).countryMenu",
                    height: Self.height
                )
                TextField(text: $number, prompt: prompt.map { Text.prompt($0) }) { Text(title) }
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .focused($isFocused)
                    .padding(.horizontal, Spacing.md)
                    .frame(minHeight: Self.height)
                    .background(Palette.sunken, in: shape)
                    .fieldBorder(focused: isFocused, error: errorMessage != nil, in: shape)
                    .accessibilityHint(errorMessage.map { Text($0) } ?? Text(verbatim: ""))
                    .accessibilityIdentifier(identifier)
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
