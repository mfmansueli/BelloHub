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

    /// The search field open on the page, under the title (CV-CL1, CV-EN2: the client-and-visit canvas, approved after
    /// D151): Clients and the client picker, where finding someone is what the screen is for, so the field is there
    /// without a tap. The system's own field, so Dynamic Type, the keyboard and Cancel are the system's.
    func belloSearchField(text: Binding<String>, prompt: Text? = nil) -> some View {
        searchable(text: text, placement: .navigationBarDrawer(displayMode: .always), prompt: prompt)
    }

    /// The search of a list that has one only once it is long (`ChoiceSearch.threshold`).
    @ViewBuilder
    func belloSearch(text: Binding<String>, isOn: Bool) -> some View {
        if isOn { belloSearch(text: text) } else { self }
    }
}
