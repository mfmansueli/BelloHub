//
//  AddressSearchSheet.swift
//  BelloHub
//

import SwiftUI

/// Finds her place's address as she types (D115): the system search field and a list of addresses in her country,
/// the native way (`searchable` in a navigation stack, Cancel in the toolbar). Picking one closes the sheet with it.
struct AddressSearchSheet: View {
    @State private var viewModel: AddressSearchViewModel
    @Environment(\.dismiss) private var dismiss
    /// The search field is ready to type in as the sheet opens: she came here to type her street.
    @FocusState private var searchFocused: Bool
    let onPick: (BusinessLocation) -> Void

    init(regionCode: String, search: (any AddressSearching)? = nil, onPick: @escaping (BusinessLocation) -> Void) {
        _viewModel = State(initialValue: search.map { AddressSearchViewModel(regionCode: regionCode, search: $0) }
            ?? AddressSearchViewModel(regionCode: regionCode))
        self.onPick = onPick
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(viewModel.suggestions.enumerated()), id: \.element.id) { index, suggestion in
                    Button { pick(suggestion) } label: {
                        ListRowContent(title: Text(verbatim: suggestion.title)) {
                            IconTile(icon: .mapPin, tint: .neutral)
                        } details: {
                            if !suggestion.subtitle.isEmpty { Text(verbatim: suggestion.subtitle) }
                        }
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("addressSearch.result.\(index)")
                    .listRowBackground(Palette.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .overlay { emptyState }
            .navigationTitle(Text("workplace.address.searchTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $viewModel.query, placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("workplace.address.search")
            )
            .searchFocused($searchFocused)
            .onAppear { searchFocused = true }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() } label: { Text("common.cancel") }
                        .accessibilityIdentifier("addressSearch.cancelButton")
                }
            }
            .overlay {
                if viewModel.isResolving { ProgressView().accessibilityIdentifier("addressSearch.resolving") }
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.suggestions.isEmpty {
            if viewModel.isOffline || viewModel.failedToResolve {
                EmptyState(icon: .wifiSlash, title: "workplace.address.offline.title",
                           message: "workplace.address.offline.message")
                    .accessibilityIdentifier("addressSearch.offline")
            } else if !viewModel.hasQuery {
                EmptyState(icon: .mapPin, title: "workplace.address.empty.title",
                           message: "workplace.address.empty.message")
                    .accessibilityIdentifier("addressSearch.empty")
            }
        }
    }

    private func pick(_ suggestion: AddressSuggestion) {
        Task {
            guard let location = await viewModel.pick(suggestion) else { return }
            onPick(location)
            dismiss()
        }
    }
}
