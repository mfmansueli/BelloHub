//
//  AddOnShowsWithList.swift
//  BelloHub
//

import SwiftUI

/// "Shows with" of an add-on (D190), pushed from its form: "Every service" (the default, as add-ons always were), or
/// the categories and services she ticks. A category takes every service in it, now and later. With nothing ticked
/// the add-on shows with every service again, so "Every service" is checked.
///
/// Identifiers: `addOnShowsWith.list`, `addOnShowsWith.every`, `addOnShowsWith.category.<index>`,
/// `addOnShowsWith.service.<index>`.
struct AddOnShowsWithList: View {
    @Binding var draft: AddOnDraft
    let services: [Service]

    private var categories: [String] { ServiceRules.categories(among: services) }
    private var isEvery: Bool { draft.serviceIDs.isEmpty && draft.categories.isEmpty }

    var body: some View {
        List {
            Section {
                row(title: Text("addOns.showsWith.every"), isOn: isEvery, identifier: "addOnShowsWith.every") {
                    draft.serviceIDs = []
                    draft.categories = []
                }
            } footer: {
                Text("addOns.showsWith.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            if !categories.isEmpty {
                Section {
                    ForEach(Array(categories.enumerated()), id: \.element) { index, category in
                        row(title: Text(verbatim: category), isOn: isChosen(category),
                            identifier: "addOnShowsWith.category.\(index)") { toggle(category) }
                    }
                } header: {
                    SectionHeader("addOns.showsWith.categories", placement: .inline)
                }
            }
            Section {
                ForEach(Array(services.enumerated()), id: \.element.id) { index, service in
                    row(title: Text(verbatim: service.name), isOn: draft.serviceIDs.contains(service.id),
                        identifier: "addOnShowsWith.service.\(index)") { toggle(service.id) }
                }
            } header: {
                SectionHeader("services.title", placement: .inline)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("addOns.showsWith"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("addOnShowsWith.list")
    }

    private func row(title: Text, isOn: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                title.font(Typography.body).foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isOn { Image(icon: .check).foregroundStyle(Palette.roseText).accessibilityHidden(true) }
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    private func isChosen(_ category: String) -> Bool {
        draft.categories.contains { ServiceCategoryBlocks.key($0) == ServiceCategoryBlocks.key(category) }
    }

    private func toggle(_ category: String) {
        if isChosen(category) {
            draft.categories.removeAll { ServiceCategoryBlocks.key($0) == ServiceCategoryBlocks.key(category) }
        } else {
            draft.categories.append(category)
        }
    }

    private func toggle(_ id: UUID) {
        if draft.serviceIDs.contains(id) {
            draft.serviceIDs.removeAll { $0 == id }
        } else {
            draft.serviceIDs.append(id)
        }
    }
}
