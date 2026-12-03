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
                    ForEach(viewModel.lists(in: group)) { list in
                        NavigationLink(value: MoreRoute.savedAnswerList(list)) {
                            row(list, place: place)
                        }
                        .listRowBackground(Palette.surface)
                        .accessibilityIdentifier("savedAnswers.list.\(list.id)")
                    }
                } header: {
                    SectionHeader(title: Text(place.title.localized(in: locale)), placement: .inline)
                }
            }
            Section {
                NavigationLink(value: MoreRoute.products) {
                    SettingsRow(icon: .box, tint: .peach, title: Text("personalization.products"))
                }
                .listRowBackground(Palette.surface)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("personalization.productsLink")
            } header: {
                sectionTitle("savedAnswers.section.other")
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
            IconTile(icon: place.icon, tint: place.tint)
        } details: {
            Text(verbatim: parts.joined(separator: " · "))
        }
        .padding(.vertical, Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private func sectionTitle(_ key: LocalizedStringKey) -> some View {
        SectionHeader(title: Text(key), placement: .inline)
    }
}
