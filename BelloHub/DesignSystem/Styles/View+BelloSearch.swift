//
//  View+BelloSearch.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The one search of a list (owner, 2026-12-03): the system's search as a magnifying glass at the top trailing
    /// corner, beside the screen's other buttons. A tap opens the field; the system's own close ends the search.
    /// Only a screen with nothing to show before she types (`AddressSearchSheet`) keeps the field open.
    func belloSearch(text: Binding<String>, prompt: Text? = nil) -> some View {
        searchable(text: text, placement: .toolbar, prompt: prompt)
            .searchToolbarBehavior(.minimize)
            .toolbar { DefaultToolbarItem(kind: .search, placement: .topBarTrailing) }
    }

    /// The search of a list that has one only once it is long (`ChoiceSearch.threshold`).
    @ViewBuilder
    func belloSearch(text: Binding<String>, isOn: Bool) -> some View {
        if isOn { belloSearch(text: text) } else { self }
    }
}
