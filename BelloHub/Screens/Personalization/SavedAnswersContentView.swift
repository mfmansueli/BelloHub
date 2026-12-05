//
//  SavedAnswersContentView.swift
//  BelloHub
//

import SwiftUI

/// More › "Respostas salvas" (D130; it was Personalization): every list of answers she reuses, one list per field,
/// grouped as the visit and the client's record offer them. A list opens `SavedAnswerListView`, where she adds,
/// renames, reorders, archives and deletes. Products keep their own screen, linked at the end.
struct SavedAnswersContentView: View {
    @State private var viewModel: SavedAnswersViewModel
    @Environment(\.locale) private var locale

    init(viewModel: SavedAnswersViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            Section {
                EmptyView()
            } footer: {
                ScreenIntro("savedOptions.intro").accessibilityIdentifier("savedAnswers.intro")
            }
            ForEach(SavedAnswerList.Group.allCases, id: \.self) { group in
                let place = group.place
                Section {
                    ForEach(viewModel.lists(in: group).filter { !isEmpty($0) }) { link($0, place: place) }
                } header: {
                    header(Text(place.title.localized(in: locale)))
                }
            }
            // The lists with nothing yet wait at the end (8K), where each says so.
            Section {
                ForEach(SavedAnswerList.Group.allCases, id: \.self) { group in
                    ForEach(viewModel.lists(in: group).filter(isEmpty)) { link($0, place: group.place) }
                }
                NavigationLink(value: MoreRoute.products) {
                    SettingsRow(icon: .box, area: .rest, title: Text("personalization.products"))
                }
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("personalization.productsLink")
            } header: {
                header(Text("savedAnswers.section.other"))
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("savedOptions.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .accessibilityIdentifier("personalization.list")
    }

    private func row(_ list: SavedAnswerList, place: RecordFieldPlace) -> some View {
        let active = viewModel.active(in: list).count
        let archived = viewModel.archived(in: list).count
        var parts: [String] = []
        // An empty list says so: "0 options" reads like a mistake (8K).
        if active == 0, archived == 0 {
            parts.append(LocalizedStringResource("savedAnswers.empty.title").resolved(in: locale))
        } else if active > 0 {
            parts.append(
                LocalizedStringResource("savedAnswers.count", defaultValue: "\(active) options").resolved(in: locale)
            )
        }
        if archived > 0 {
            parts.append(LocalizedStringResource(
                "savedAnswers.archivedCount", defaultValue: "\(archived) archived"
            ).resolved(in: locale))
        }
        if let profession = viewModel.professionName(of: list) { parts.append(profession) }
        return ListRowContent(title: Text(verbatim: viewModel.name(of: list))) {
            IconTile(icon: place.icon, area: .clients)
        } details: {
            Text(spoken: parts.joined(separator: " · "), locale: locale)
        }
        .padding(.vertical, Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private func isEmpty(_ list: SavedAnswerList) -> Bool {
        viewModel.active(in: list).isEmpty && viewModel.archived(in: list).isEmpty
    }

    private func link(_ list: SavedAnswerList, place: RecordFieldPlace) -> some View {
        NavigationLink(value: MoreRoute.savedAnswerList(list)) { row(list, place: place) }
            .listRowBackground(Palette.surface)
            .accessibilityIdentifier("savedAnswers.list.\(list.id)")
    }

    /// Flush with the card under it.
    private func header(_ title: Text) -> some View {
        SectionHeader(title: title, placement: .inline)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
    }
}
