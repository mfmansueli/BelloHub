//
//  PhoneCountrySheet.swift
//  BelloHub
//

import SwiftUI

/// Every country a number can be of, searchable by name and code, the suggested one first. A sheet and not a push
/// (a written exception to D108, plan decision I): the form stays where it is under the country control.
struct PhoneCountrySheet: View {
    let selected: String?
    let idPrefix: String
    let onChoose: (String) -> Void

    private let countries: [PhoneCountry]
    private let suggested: String?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        countries: [PhoneCountry], selected: String?, suggested: String?, idPrefix: String,
        onChoose: @escaping (String) -> Void
    ) {
        self.countries = countries
        self.selected = selected
        self.suggested = suggested
        self.idPrefix = idPrefix
        self.onChoose = onChoose
    }

    var body: some View {
        let choices = PhoneCountryChoices(countries: countries, suggested: suggested, locale: locale).choices
        let byCode = Dictionary(uniqueKeysWithValues: choices.map { ($0.id, $0) })
        NavigationStack {
            ChoiceListView(
                title: "phone.country.title",
                options: choices.map {
                    ChoiceOption(
                        id: $0.id, title: $0.name, subtitle: $0.shownCode, identifier: $0.id, emoji: $0.flag
                    )
                },
                selection: .single(Binding(get: { selected }, set: choose)),
                idPrefix: idPrefix,
                matches: { option, query in
                    byCode[option.id].map { PhoneCountryChoices.matches($0, query: query) } ?? false
                }
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("\(idPrefix).closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
    }

    /// Closes also when the choice does not stick: a number that carries its own code keeps its country.
    private func choose(_ code: String?) {
        if let code { onChoose(code) }
        dismiss()
    }
}
