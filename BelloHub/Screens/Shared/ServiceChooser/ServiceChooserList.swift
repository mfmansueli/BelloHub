//
//  ServiceChooserList.swift
//  BelloHub
//

import SwiftUI

/// The one list a visit's service is chosen from (D182, D183), pushed from New appointment and Edit visit: her
/// services in the same blocks as the Services screen and her booking page (`ServiceCategoryBlocks`: up to two
/// categories open, more start closed with "See all N"), the system search from eight services, "New service" first
/// and, where the form allows it, a "None" row. A plain service is chosen at once and the list closes. A service with
/// options opens them under it, like on her page: with "Just one" a tap on an option chooses and closes; with "One or
/// more" she checks them and Done closes. Her own rows offer Edit and Delete by swipe and long press (PICK-2).
///
/// Identifiers: `<idPrefix>.list`, rows `<idPrefix>.<index>` (in the order shown), options `<idPrefix>.option.<index>`,
/// `<idPrefix>.seeAll.<block id>`, `<idPrefix>.none`, `<idPrefix>.newButton`, `<idPrefix>.doneButton`,
/// `<idPrefix>.empty`, `<idPrefix>.loading`, `<idPrefix>.error`.
struct ServiceChooserList: View {
    let services: [Service]
    var order: [String]?
    /// The service chosen now and its options.
    let chosenID: UUID?
    var chosenOptions: [UUID] = []
    let formatters: Formatters
    let idPrefix: String
    /// The row that keeps no service (a plan with no service, a visit's own old service); nil when one is required.
    var noneTitle: String?
    var onNone: (() -> Void)?
    var onAdd: (() -> Void)?
    var isLoading = false
    var errorMessage: String?
    var retry: (() -> Void)?
    var onEdit: ((UUID) -> Void)?
    var onDelete: ((UUID) -> Void)?
    let onChoose: (UUID, [UUID]) -> Void

    @State private var query = ""
    @State private var opened: Set<String> = []
    /// The service with options she tapped, and the options checked so far.
    @State private var expanded: UUID?
    @State private var pending: [UUID] = []
    /// A choice made by a tap here, which closes the list itself; any other change of `chosenID` came from outside.
    @State private var choseHere = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var offered: [Service] { ServiceChooserRules.offered(services) }
    private var blocks: [ServiceCategoryBlock] { ServiceCategoryBlocks.blocks(of: offered, order: order) }
    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var expandedService: Service? { offered.first { $0.id == expanded } }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("newAppointment.serviceList.title"))
            .navigationBarTitleDisplayMode(.inline)
            .belloSearch(text: $query, isOn: ServiceSearch.showsSearch(serviceCount: offered.count))
            .toolbar {
                if let service = expandedService, ServiceOptionRules.choice(of: service) == .oneOrMore {
                    ToolbarItem(placement: .confirmationAction) {
                        ToolbarConfirmButton { choose(service, options: pending) }
                            .disabled(!ServiceOptionRules.isValidChoice(pending, for: service))
                            .accessibilityIdentifier("\(idPrefix).doneButton")
                    }
                }
            }
            .onAppear {
                // A service with options chosen before opens with its options, so she sees what she picked.
                let chosen = offered.first { $0.id == chosenID }
                if let chosen, ServiceOptionRules.hasOptions(chosen) {
                    expanded = chosen.id
                    pending = chosenOptions
                }
            }
            // The service "New service" just created is chosen from outside: back to the form at once, as after a
            // tap (the list it replaced did the same); one with options opens them here first. A choice that goes
            // back to none (the chosen service was deleted here) keeps the list open.
            .onChange(of: chosenID) { _, chosen in
                guard let chosen, !choseHere else { return }
                if let service = offered.first(where: { $0.id == chosen }), ServiceOptionRules.hasOptions(service) {
                    expanded = service.id
                    pending = []
                } else {
                    dismiss()
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if isLoading && offered.isEmpty {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("\(idPrefix).loading")
        } else if let errorMessage, offered.isEmpty {
            ErrorNotice(message: errorMessage, actionTitle: "services.retry", action: { retry?() })
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("\(idPrefix).error")
        } else if offered.isEmpty {
            EmptyState(
                icon: .sparkle, title: "newAppointment.serviceList.empty.title",
                message: "newAppointment.serviceList.empty.message",
                actions: onAdd.map { add in
                    [.primary(Text("newAppointment.service.new"), id: "\(idPrefix).empty.newButton") { add() }]
                } ?? []
            )
            .accessibilityIdentifier("\(idPrefix).empty")
            .centeredOnScreen()
        } else {
            list
        }
    }

    private var list: some View {
        List {
            if !isSearching, onAdd != nil || noneTitle != nil {
                Section {
                    if let onAdd {
                        Button(action: onAdd) { AddRowLabel(title: "newAppointment.service.new") }
                            .listRowBackground(Palette.surface)
                            .accessibilityIdentifier("\(idPrefix).newButton")
                    }
                    if let noneTitle { noneRow(noneTitle) }
                }
            }
            if isSearching {
                let found = ServiceSearch.filter(blocks.flatMap(\.services), query: query)
                Section {
                    if found.isEmpty { ContentUnavailableView.search(text: query).listRowBackground(Color.clear) }
                    ForEach(found) { service in serviceRows(service) }
                }
            } else {
                ForEach(blocks) { block in blockSection(block) }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("\(idPrefix).list")
    }

    private func blockSection(_ block: ServiceCategoryBlock) -> some View {
        let isOpen = !ServiceCategoryBlocks.startsClosed(blocks) || opened.contains(block.id)
            || block.services.contains { $0.id == chosenID || $0.id == expanded }
        let visible = ServiceCategoryBlocks.visible(block, isOpen: isOpen)
        return Section {
            ForEach(visible.shown) { service in serviceRows(service) }
            if visible.hidden > 0 {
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
                .accessibilityIdentifier("\(idPrefix).seeAll.\(block.id)")
            }
        } header: {
            if ServiceCategoryBlocks.showsTitles(blocks), let name = block.categoryName {
                SectionHeader(title: Text(verbatim: name), placement: .inline)
            } else if ServiceCategoryBlocks.showsTitles(blocks) {
                SectionHeader("services.block.uncategorized", placement: .inline)
            }
        }
    }

    // MARK: - Rows

    @ViewBuilder
    private func serviceRows(_ service: Service) -> some View {
        Button { tap(service) } label: {
            checkRow(
                title: service.name, detail: detail(of: service),
                isOn: service.id == chosenID && (expanded != service.id || !ServiceOptionRules.hasOptions(service))
            )
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) { rowActions(service.id) }
        .contextMenu { rowActions(service.id) }
        // The Delete question opens from this row (`anchor: .row` keyed by the service's id), as in every list.
        .confirmationRow(service.id)
        // Numbered in the order shown, as every choice list (`ChoiceListView`), so the UI tests read both the same.
        .accessibilityIdentifier("\(idPrefix).\(blocks.flatMap(\.services).firstIndex { $0.id == service.id } ?? 0)")
        if expanded == service.id {
            ForEach(Array(ServiceOptionRules.options(of: service).enumerated()), id: \.element.id) { index, option in
                Button { tap(option, of: service) } label: {
                    checkRow(title: option.name, detail: detail(of: option), isOn: pending.contains(option.id))
                        .padding(.leading, Spacing.md)
                }
                .buttonStyle(.belloRow)
                .listRowBackground(Palette.surface)
                .accessibilityIdentifier("\(idPrefix).option.\(index)")
            }
        }
    }

    private func noneRow(_ title: String) -> some View {
        Button {
            onNone?()
            dismiss()
        } label: { checkRow(title: title, detail: nil, isOn: chosenID == nil) }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .accessibilityIdentifier("\(idPrefix).none")
    }

    private func checkRow(title: String, detail: String?, isOn: Bool) -> some View {
        HStack(spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: title).font(Typography.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(verbatim: detail).font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isOn { Image(icon: .check).foregroundStyle(Palette.roseText).accessibilityHidden(true) }
        }
        .frame(minHeight: Spacing.touchTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    @ViewBuilder
    private func rowActions(_ id: UUID) -> some View {
        if let onDelete {
            SwipeDeleteButton(title: Text("choice.action.delete"), icon: .trash, place: .swipe,
                              identifier: "\(idPrefix).deleteAction") { onDelete(id) }
        }
        if let onEdit {
            Button { onEdit(id) } label: {
                Label { Text("choice.action.edit") } icon: { Image(icon: .pencil) }
            }
            .tint(SwipePalette.neutral)
        }
    }

    // MARK: - Text and actions

    /// "30 min · $60", "8 options · From $40": her own price words (N1, `ServicePriceLine`), so a value kept under
    /// "Don't show" shows and a service without one shows only its time. It never warns about price: in the app she
    /// books any service.
    private func detail(of service: Service) -> String {
        let length = switch ServiceRowDetail(service) {
        case .minutes(let minutes): formatters.duration(minutes: minutes)
        case .sessions: formatters.duration(minutes: service.durationMinutes)
        case .options(let count):
            LocalizedStringResource("services.row.options", defaultValue: "\(count) options").resolved(in: locale)
        }
        return [length, ServicePriceLine(service).words(formatters: formatters, locale: locale)].compactMap { $0 }
            .joined(separator: " · ")
    }

    private func detail(of option: ServiceOption) -> String {
        ([formatters.duration(minutes: option.minutes)] + [option.priceAmount.map(formatters.money)].compactMap { $0 })
            .joined(separator: " · ")
    }

    private func tap(_ service: Service) {
        guard ServiceOptionRules.hasOptions(service) else {
            choose(service, options: [])
            return
        }
        withAnimation(reduceMotion ? nil : .default) {
            expanded = expanded == service.id ? nil : service.id
            pending = service.id == chosenID ? chosenOptions : []
        }
    }

    private func tap(_ option: ServiceOption, of service: Service) {
        pending = ServiceChooserRules.toggling(option.id, in: pending, of: service)
        if ServiceOptionRules.choice(of: service) == .one { choose(service, options: pending) }
    }

    private func choose(_ service: Service, options: [UUID]) {
        choseHere = true
        onChoose(service.id, options)
        dismiss()
    }
}
