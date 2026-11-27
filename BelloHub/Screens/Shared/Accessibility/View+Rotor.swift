//
//  View+Rotor.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Adds the screen's custom VoiceOver rotors (accessibility-excellence.md section 3, item 1): a VoiceOver user
    /// turns the rotor to "Visits" and flicks visit to visit instead of swiping through every hour. A rotor with no
    /// stop is left out, so the rotor never offers an empty list. The stops are the elements marked
    /// `rotorStop(_:)` inside this view; `namespace` is passed down to them through the environment.
    func rotors(_ rotors: [ScreenRotor], in namespace: Namespace.ID, locale: Locale) -> some View {
        let shown = rotors.filter { !$0.entries.isEmpty }
        return accessibilityRotors(shown, in: namespace, locale: locale)
            .environment(\.rotorNamespace, namespace)
    }

    /// A rotor over the rows of a lazy `List` or `LazyVStack`: each entry's `id` is the id of its row (the
    /// `ForEach` identity or an `.id(_:)`), so VoiceOver scrolls to a row that is not drawn yet, which a namespace
    /// stop cannot do. `isOffered` should follow data that rarely changes (does any client have an allergy at all),
    /// not the search: switching it re-creates the list, and with it the search field's focus and the scroll position.
    @ViewBuilder
    func lazyRotor<Entry: Identifiable>(
        _ title: LocalizedStringResource, entries: [Entry], label: KeyPath<Entry, String>, isOffered: Bool,
        locale: Locale
    ) -> some View {
        if isOffered {
            accessibilityRotor(Text(title.localized(in: locale)), entries: entries, entryLabel: label)
        } else {
            self
        }
    }

    /// This element is the stop `id` of the screen's rotors.
    func rotorStop(_ id: String) -> some View {
        modifier(RotorStopModifier(id: id))
    }

    /// SwiftUI takes one `accessibilityRotor` per call, so the screen's rotors are chained; a screen has at most three.
    @ViewBuilder
    private func accessibilityRotors(_ rotors: [ScreenRotor], in namespace: Namespace.ID, locale: Locale) -> some View {
        switch rotors.count {
        case 0:
            self
        case 1:
            rotor(rotors[0], in: namespace, locale: locale)
        case 2:
            rotor(rotors[0], in: namespace, locale: locale).rotor(rotors[1], in: namespace, locale: locale)
        default:
            rotor(rotors[0], in: namespace, locale: locale).rotor(rotors[1], in: namespace, locale: locale)
                .rotor(rotors[2], in: namespace, locale: locale)
        }
    }

    private func rotor(_ rotor: ScreenRotor, in namespace: Namespace.ID, locale: Locale) -> some View {
        accessibilityRotor(Text(rotor.title.localized(in: locale))) {
            ForEach(rotor.entries) { entry in
                AccessibilityRotorEntry(Text(verbatim: entry.label), id: entry.id, in: namespace)
            }
        }
    }
}
