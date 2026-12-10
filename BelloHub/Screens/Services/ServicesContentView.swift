//
//  ServicesContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.1: a native `List`, because dragging, swipe actions and the edit-mode controls come with it and work
/// with VoiceOver, Switch Control and Dynamic Type for free. Her services sit in blocks by category (D182), with the
/// same rule as her booking page (`ServiceCategoryBlocks`): up to two blocks the list is open; with more, each block
/// shows three services and "See all N". Packages are the last block. Tap a service to change it; swipe to switch it
/// off or delete it; Edit reorders inside a block. One "+" menu adds a service, a package or a category. Below the
/// list sit the screens about what she offers besides services: categories, add-ons and products.
struct ServicesContentView: View {
    @State private var viewModel: ServicesViewModel
    @State private var editor: ServiceEditorMode?
    @State private var packageEditor: PackageEditorMode?
    @State private var pendingDeletion: Service?
    /// The closed blocks she opened with "See all".
    @State private var opened: Set<String> = []
    @State private var query = ""
    @State private var editMode = EditMode.inactive
    @State private var asksCategoryName = false
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let profile: ProfileService

    init(
        repository: (any ServicesRepository)?, profile: ProfileService, locale: Locale,
        waitlist: @escaping @MainActor () -> [WaitlistRequest] = { [] }, toasts: ToastService? = nil,
        merger: (any DuplicateMergeRepository)? = nil
    ) {
        self.profile = profile
        _viewModel = State(initialValue: ServicesViewModel(
            repository: repository, locale: locale, categoryStore: profile, waitlist: waitlist, toasts: toasts,
            merger: merger
        ))
    }

    private var blocks: [ServiceCategoryBlock] { viewModel.blocks }
    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        list
            // Nothing to list yet: the empty state floats on the mist, as every empty screen.
            .background { if viewModel.showsEmptyState { MistBackdrop() } else { Palette.bg.ignoresSafeArea() } }
            .navigationTitle(Text("services.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .belloSearch(text: $query, isOn: ServiceSearch.showsSearch(serviceCount: viewModel.services.count))
            .environment(\.editMode, $editMode)
            .task { await viewModel.loadAsync() }
            .belloSheet(item: $editor) { mode in
                ServiceEditorSheet(mode: mode, viewModel: viewModel, formatters: formatters)
            }
            .belloSheet(item: $packageEditor) { mode in
                PackageEditorSheet(mode: mode, viewModel: viewModel, formatters: formatters)
            }
            .newServiceCategoryAlert(isPresented: $asksCategoryName, idPrefix: "services.newCategory") { name in
                // The next step is obvious: the first service of the new category.
                Task { if let added = await viewModel.addCategory(name) { editor = .addInCategory(added) } }
            }
            .serviceDeletionDialog(
                $pendingDeletion, anchor: .row, viewModel: viewModel, identifier: "services.deleteConfirmButton",
                onConfirm: { service in Task { await viewModel.delete(service) } }
            )
    }

    // MARK: - List

    private var list: some View {
        List {
            notices
            servicesContent
            ServicesLinksSection(viewModel: viewModel)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
    }

    @ViewBuilder
    private var notices: some View {
        // One slot (D125): a change that did not save first; a list that could not be read waits for it.
        if let message = viewModel.saveErrorMessage {
            Section {
                ErrorNotice(message: message, actionTitle: "services.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("services.saveError")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        } else if let message = viewModel.errorMessage {
            Section {
                ErrorNotice(message: message, actionTitle: "services.retry", action: viewModel.load)
                    .accessibilityIdentifier("services.error")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        } else if !viewModel.duplicateGroups.isEmpty, !isSearching {
            Section {
                DuplicateMergeLine(
                    line: Text(LocalizedStringResource(
                        "services.duplicates.line", defaultValue: "Same service twice: \(viewModel.duplicateNames)"
                    )),
                    message: Text("services.duplicates.message"), identifier: "services.duplicates",
                    onMerge: viewModel.mergeDuplicates, onKeep: viewModel.keepDuplicates
                )
                .listRowBackground(Palette.surface)
            }
        }
    }

    // MARK: - Services

    @ViewBuilder
    private var servicesContent: some View {
        if viewModel.showsEmptyState {
            Section {
                EmptyState(
                    icon: .scissors, title: "services.empty.title", message: "services.empty.message",
                    actions: [.primary(Text("services.add"), id: "services.empty.addButton") { editor = .add }]
                )
                .accessibilityIdentifier("services.empty")
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
        } else if viewModel.showsSkeleton {
            Section {
                ForEach(0..<3, id: \.self) { _ in Skeleton(height: 72).listRowBackground(Palette.surface) }
            }
        } else if isSearching {
            searchResults
        } else {
            ForEach(blocks) { block in blockSection(block) }
        }
    }

    private func blockSection(_ block: ServiceCategoryBlock) -> some View {
        let visible = ServicesListRules.visible(
            block, among: blocks, opened: opened, isEditing: editMode.isEditing
        )
        return Section {
            ForEach(Array(visible.shown.enumerated()), id: \.element.id) { index, service in
                row(service)
                    // The swipe's twins and Move up / down in the long-press menu: no swipe or drag needed (AX-M).
                    .reorderActions(
                        index: index, count: block.services.count,
                        move: { viewModel.move(in: block, from: $0, to: $1) },
                        rowActions: { swipeActions(for: service, place: .menu) }
                    )
            }
            .onMove { source, destination in viewModel.move(in: block, from: source, to: destination) }
            .onDelete { offsets in
                // The edit-mode minus lands here; she is asked before anything is deleted.
                pendingDeletion = offsets.first.map { visible.shown[$0] }
            }
            if visible.hidden > 0 { seeAllButton(block) }
        } header: {
            if ServiceCategoryBlocks.showsTitles(blocks) {
                SectionHeader(
                    title: Text(verbatim: title(of: block)),
                    trailing: .note(Text(block.services.count, format: .number)),
                    placement: .inline
                )
                .accessibilityIdentifier("services.block.\(block.id)")
            }
        }
    }

    private var searchResults: some View {
        let found = ServiceSearch.filter(blocks.flatMap(\.services), query: query)
        return Section {
            if found.isEmpty {
                ContentUnavailableView.search(text: query).listRowBackground(Color.clear)
            }
            ForEach(found) { service in row(service) }
        }
    }

    private func row(_ service: Service) -> some View {
        Button { open(service) } label: {
            ServiceRow(service: service, title: title(of: service), formatters: formatters)
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .swipeActions(edge: .trailing, allowsFullSwipe: false) { swipeActions(for: service) }
        .accessibilityIdentifier("services.row.\(service.id.uuidString)")
        .confirmationRow(service.id)
        .accessibilityHint(Text("services.row.hint"))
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

    @ViewBuilder
    private func swipeActions(for service: Service, place: SwipeDeleteButton.Place = .swipe) -> some View {
        SwipeDeleteButton(
            title: Text("services.delete.action"), place: place,
            identifier: "services.deleteAction.\(service.id.uuidString)"
        ) { pendingDeletion = service }
        Button { viewModel.setActive(!service.isActive, for: service) } label: {
            Text(service.isActive ? "services.switchOff" : "services.switchOn")
        }
        .tint(SwipePalette.positive)
        .accessibilityIdentifier("services.activeAction.\(service.id.uuidString)")
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if viewModel.services.count > 1 {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton().accessibilityIdentifier("services.editButton")
            }
        }
        ToolbarItem(placement: .topBarTrailing) { addMenu }
    }

    /// One "+" (D182): a service, a package (once she has a service to make one of) or a category.
    private var addMenu: some View {
        Menu {
            Button { editor = .add } label: { Label { Text("services.add.service") } icon: { Image(icon: .scissors) } }
                .accessibilityIdentifier("services.add.service")
            if viewModel.services.contains(where: { !$0.isPackage }) {
                Button { packageEditor = .add } label: {
                    Label { Text("services.add.package") } icon: { Image(icon: .layers) }
                }
                .accessibilityIdentifier("services.add.package")
            }
            Button { asksCategoryName = true } label: {
                Label { Text("services.category.name") } icon: { Image(icon: .tag) }
            }
            .accessibilityIdentifier("services.add.category")
        } label: {
            Image(icon: .plus).accessibilityLabel(Text("services.add.menu"))
        }
        .accessibilityIdentifier("services.addButton")
    }

    // MARK: - Helpers

    private func open(_ service: Service) {
        if service.isPackage { packageEditor = .edit(service) } else { editor = .edit(service) }
    }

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

    private var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}
