//
//  ServicesBlockSection.swift
//  BelloHub
//

import SwiftUI

/// One block of the Services list (D182, D262, canvas L1, L2, L10, L12): its title with the count and, for her own
/// categories, the "···" menu (`ServiceBlockHeader`); its services (three and "See all N" while the list starts
/// closed, every one while she reorders); or, for a category with no service yet, "No services yet" and "Add service".
/// Each row's long-press menu moves it without a drag (AX-M), starts Reorder and repeats the swipe.
struct ServicesBlockSection: View {
    let section: ServicesListSection
    let viewModel: ServicesViewModel
    let showsTitle: Bool
    @Binding var opened: Set<String>
    let isEditing: Bool
    let formatters: Formatters
    let actions: ServicesListActions

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        switch section {
        case .block(let block): blockSection(block)
        case .emptyCategory(let name): emptySection(name)
        }
    }

    // MARK: - Blocks

    private func blockSection(_ block: ServiceCategoryBlock) -> some View {
        let visible = ServicesListRules.visible(
            block, among: viewModel.blocks, opened: opened, isEditing: isEditing
        )
        return Section {
            ForEach(Array(visible.shown.enumerated()), id: \.element.id) { index, service in
                row(service)
                    .reorderActions(
                        index: index, count: block.services.count,
                        move: { viewModel.move(in: block, from: $0, to: $1) },
                        rowActions: { menuActions(for: service) }
                    )
            }
            .onMove { source, destination in viewModel.move(in: block, from: source, to: destination) }
            .onDelete { offsets in
                // The edit-mode minus lands here; she is asked before anything is deleted.
                if let service = offsets.first.map({ visible.shown[$0] }) { actions.delete(service) }
            }
            if visible.hidden > 0 { seeAllButton(block) }
        } header: {
            if showsTitle { header(title: title(of: block), count: block.services.count, id: block.id) }
        }
    }

    /// A category she made with no service yet (L12): in view, so she has where to put the first one.
    private func emptySection(_ name: String) -> some View {
        Section {
            Text("serviceCategories.noServices").font(Typography.meta).foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .listRowBackground(Palette.surface)
            Button { actions.newService(name) } label: { AddRowLabel(title: "services.add") }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("services.emptyCategory.addButton.\(ServiceCategoryBlocks.key(name))")
        } header: {
            header(title: name, count: 0, id: section.id)
        }
    }

    private func header(title: String, count: Int, id: String) -> some View {
        // Keyed by the category's name: Delete category asks about the name, from this header.
        ServiceBlockHeader(title: title, count: count, blockID: id, actions: section.categoryName.map(menuActions))
            .confirmationRow(section.categoryName ?? id)
    }

    private func menuActions(_ category: String) -> ServiceBlockHeader.Actions {
        ServiceBlockHeader.Actions(
            canMoveUp: viewModel.canMoveCategory(category, by: -1),
            canMoveDown: viewModel.canMoveCategory(category, by: 1),
            newService: { actions.newService(category) },
            rename: { actions.renameCategory(category) },
            moveUp: { viewModel.moveCategory(category, by: -1) },
            moveDown: { viewModel.moveCategory(category, by: 1) },
            delete: { actions.deleteCategory(category) }
        )
    }

    // MARK: - Rows

    private func row(_ service: Service) -> some View {
        ServiceListRow(
            service: service, title: title(of: service), formatters: formatters,
            onOpen: { actions.open(service) }, onDelete: { actions.delete(service) },
            onSetActive: { viewModel.setActive($0, for: service) }, showsMenu: false
        )
    }

    /// The long-press menu after the moves: Reorder (L8), then the swipe's twins.
    @ViewBuilder
    private func menuActions(for service: Service) -> some View {
        if viewModel.services.count > 1 {
            Button(action: actions.reorder) { Text("services.reorder") }
                .accessibilityIdentifier("services.reorderAction")
        }
        SwipeRowActionButtons(
            actions: ServiceListRow.actions(
                for: service, onOpen: { actions.open(service) }, onDelete: { actions.delete(service) },
                onSetActive: { viewModel.setActive($0, for: service) }
            ),
            place: .menu
        )
    }

    private func seeAllButton(_ block: ServiceCategoryBlock) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .default) { _ = opened.insert(block.id) }
        } label: {
            Text(spoken: LocalizedStringResource(
                "services.block.seeAll", defaultValue: "See all \(block.services.count)"
            ), locale: locale)
            .font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
            "services.block.seeAll.spoken", defaultValue: "See all \(block.services.count) in \(title(of: block))"
        ).resolved(in: locale))))
        .accessibilityIdentifier("services.seeAll.\(block.id)")
    }

    // MARK: - Text

    private func title(of service: Service) -> String {
        service.isPackage ? PackageRules.title(of: service, among: viewModel.services) : service.name
    }

    private func title(of block: ServiceCategoryBlock) -> String {
        switch block.kind {
        case .category(let name): name
        case .uncategorized: LocalizedStringResource("services.block.uncategorized").resolved(in: locale)
        case .packages: LocalizedStringResource("services.block.packages").resolved(in: locale)
        }
    }
}
