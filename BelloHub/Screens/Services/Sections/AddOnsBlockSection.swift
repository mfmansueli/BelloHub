//
//  AddOnsBlockSection.swift
//  BelloHub
//

import SwiftUI

/// Add-ons, the last block of the Services list (D262, canvas L12; the Add-ons screen is gone): each add-on as "Henna ·
/// +15 min · +$25 · with Brows" that opens its form (A1), swipe or long press to switch it off or on, delete it or move
/// it. Under the title, one quiet line when more are switched on than her page offers (SET-15). It closes with "See all
/// N" when the service blocks start closed; it does not count towards that rule (her page has no such block).
///
/// Identifiers: `services.addOnsBlock`, rows `addOns.row.<id>`, `addOns.limitNotice`, `addOns.deleteAction.<id>`,
/// `addOns.activeAction.<id>`, `services.seeAll.addOns`.
struct AddOnsBlockSection: View {
    let viewModel: AddOnsViewModel
    let blocks: [ServiceCategoryBlock]
    @Binding var opened: Set<String>
    let isEditing: Bool
    let formatters: Formatters
    let onOpen: (AddOn) -> Void
    let onDelete: (AddOn) -> Void
    let onReorder: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let visible = ServicesListRules.visibleAddOns(
            viewModel.addOns, among: blocks, opened: opened, isEditing: isEditing
        )
        Section {
            ForEach(Array(visible.shown.enumerated()), id: \.element.id) { index, addOn in
                row(addOn)
                    .reorderActions(
                        index: index, count: viewModel.addOns.count, move: { viewModel.move(from: $0, to: $1) },
                        rowActions: {
                            if viewModel.addOns.count > 1 {
                                Button(action: onReorder) { Text("services.reorder") }
                            }
                            SwipeRowActionButtons(actions: actions(for: addOn), place: .menu)
                        }
                    )
            }
            .onMove { source, destination in viewModel.move(from: source, to: destination) }
            .onDelete { offsets in if let addOn = offsets.first.map({ visible.shown[$0] }) { onDelete(addOn) } }
            if visible.hidden > 0 { seeAll }
        } header: {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                SectionHeader(
                    title: Text("addOns.title"), trailing: .note(Text(viewModel.addOns.count, format: .number)),
                    placement: .inline, identifier: "services.addOnsBlock"
                )
                if viewModel.leavesAddOnsOut {
                    Text(spoken: LocalizedStringResource(
                        "addOns.limitNotice",
                        defaultValue: """
                        Your page offers only the first \(PublishPayloads.addOnsLimit). \
                        Drag the ones you want to the top.
                        """
                    ), locale: locale)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .textCase(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("addOns.limitNotice")
                }
            }
        }
    }

    // MARK: - Rows

    private func row(_ addOn: AddOn) -> some View {
        Button { onOpen(addOn) } label: {
            AddOnRow(
                addOn: addOn,
                showsWith: AddOnRules.showsWithNames(
                    categories: addOn.showsWithCategories ?? [], serviceIDs: addOn.showsWithServiceIDs ?? [],
                    among: viewModel.services
                ),
                formatters: formatters
            )
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .swipeRowSwipes(actions(for: addOn))
        .accessibilityIdentifier("addOns.row.\(addOn.id.uuidString)")
        .accessibilityHint(Text("addOns.row.hint"))
        .confirmationRow(addOn.id)
    }

    /// D363: Edit (it opens the add-on) and Delete trailing, Switch off / on leading, all of them in the menu.
    private func actions(for addOn: AddOn) -> SwipeRowActions {
        SwipeRowActions(
            edit: .init(identifier: "addOns.editAction.\(addOn.id.uuidString)") { onOpen(addOn) },
            delete: .init(
                title: Text("addOns.delete.action"), identifier: "addOns.deleteAction.\(addOn.id.uuidString)"
            ) { onDelete(addOn) },
            state: .init(isOn: addOn.isOffered, identifier: "addOns.activeAction.\(addOn.id.uuidString)") {
                viewModel.setOffered($0, for: addOn)
            }
        )
    }

    private var seeAll: some View {
        Button {
            withAnimation(reduceMotion ? nil : .default) { _ = opened.insert(ServicesListRules.addOnsBlockID) }
        } label: {
            Text(spoken: LocalizedStringResource(
                "services.block.seeAll", defaultValue: "See all \(viewModel.addOns.count)"
            ), locale: locale)
            .font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .accessibilityIdentifier("services.seeAll.\(ServicesListRules.addOnsBlockID)")
    }
}
