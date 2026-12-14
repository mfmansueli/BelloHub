//
//  ServicesContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.1 (D262, canvas `servicos-editor-2026-12` L1-L14): one page over the mist. A native `List`, because
/// dragging, swipe actions and the edit mode come with it and work with VoiceOver, Switch Control and Dynamic Type.
/// Her services sit in blocks by category (D182), with the same rule as her booking page (`ServiceCategoryBlocks`): up
/// to two blocks the list is open; with more, each block shows three services and "See all N". Each category's title
/// has a "···" menu (new service here, rename, move, delete); a category with no service yet stays as an empty block;
/// packages, then add-ons, are the last blocks. One "Add" menu in the corner adds a service, a package, an add-on or a
/// category. Tap a row to change it (on its value when it waits for one); swipe to switch it off or delete it; Reorder
/// in a row's long-press menu turns on the drag. Right after setup, an invitation leads to Set prices (L3).
struct ServicesContentView: View {
    @State private var viewModel: ServicesViewModel
    @State private var addOns: AddOnsViewModel
    @State private var editor: ServiceEditorMode?
    @State private var packageEditor: PackageEditorMode?
    @State private var addOnEditor: AddOnEditorMode?
    @State private var pendingDeletion: Service?
    @State private var pendingAddOnDeletion: AddOn?
    @State private var renamingCategory: String?
    @State private var deletingCategory: String?
    /// The closed blocks she opened with "See all".
    @State private var opened: Set<String> = []
    @State private var query = ""
    @State private var editMode = EditMode.inactive
    @State private var asksCategoryName = false
    /// "Set prices" of the invitation (L3): every missing value on one screen (`SetPricesView`, V1).
    @State private var showsSetPrices = false
    /// Her prices were saved from the invitation: it stays on this visit without its button (V4, FD-60).
    @State private var pricesSaved = false
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let profile: ProfileService

    init(
        repository: (any ServicesRepository)?, catalog: (any CatalogRepository)?, profile: ProfileService,
        locale: Locale, waitlist: @escaping @MainActor () -> [WaitlistRequest] = { [] }, toasts: ToastService? = nil,
        merger: (any DuplicateMergeRepository)? = nil
    ) {
        self.profile = profile
        _viewModel = State(initialValue: ServicesViewModel(
            repository: repository, locale: locale, categoryStore: profile, waitlist: waitlist, toasts: toasts,
            merger: merger
        ))
        _addOns = State(initialValue: AddOnsViewModel(repository: catalog, locale: locale, toasts: toasts))
    }

    private var sections: [ServicesListSection] { viewModel.sections }
    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        list
            .screenMist()
            .navigationTitle(Text("services.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .belloSearch(text: $query, isOn: ServiceSearch.showsSearch(serviceCount: viewModel.services.count))
            .environment(\.editMode, $editMode)
            .task {
                async let services: Void = viewModel.loadAsync()
                async let extras: Void = addOns.loadAsync()
                _ = await (services, extras)
            }
            .belloSheet(isPresented: $showsSetPrices) {
                SetPricesView {
                    pricesSaved = true
                    viewModel.load()
                }
            }
            .belloSheet(item: $editor) { mode in
                ServiceEditorSheet(mode: mode, viewModel: viewModel, formatters: formatters)
            }
            .belloSheet(item: $packageEditor) { mode in
                PackageEditorSheet(mode: mode, viewModel: viewModel, formatters: formatters)
            }
            .belloSheet(item: $addOnEditor) { mode in
                AddOnEditorSheet(mode: mode, viewModel: addOns, formatters: formatters)
            }
            .newServiceCategoryAlert(isPresented: $asksCategoryName, idPrefix: "services.newCategory") { name in
                // The next step is obvious: the first service of the new category.
                Task { if let added = await viewModel.addCategory(name) { editor = .addInCategory(added) } }
            }
            .serviceCategoryRenameAlert($renamingCategory, idPrefix: "services.category") { category, name in
                Task { await viewModel.renameCategory(category, to: name) }
            }
            .serviceCategoryDeletionDialog(
                $deletingCategory, anchor: .row, serviceCount: viewModel.serviceCount(in:),
                identifier: "services.category.deleteConfirmButton",
                onConfirm: { category in Task { await viewModel.deleteCategory(category) } }
            )
            .serviceDeletionDialog(
                $pendingDeletion, anchor: .row, viewModel: viewModel, identifier: "services.deleteConfirmButton",
                onSwitchOff: { viewModel.setActive(false, for: $0) },
                onConfirm: { service in Task { await viewModel.delete(service) } }
            )
            .addOnDeletionDialog(
                $pendingAddOnDeletion, anchor: .row, identifier: "addOns.deleteConfirmButton",
                onConfirm: { addOn in Task { await addOns.delete(addOn) } }
            )
            .onChange(of: editor) { _, mode in
                // An add-on's "Shows with" names her services: read them again once a service form closed.
                if mode == nil { addOns.load() }
            }
    }

    // MARK: - List

    private var list: some View {
        List {
            notices
            if showsInvitation || pricesSaved, !isSearching, !editMode.isEditing {
                Section {
                    ServicesInvitationCard(onSetPrices: setPricesAction)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            servicesContent
            if !isSearching, !addOns.addOns.isEmpty {
                AddOnsBlockSection(
                    viewModel: addOns, blocks: viewModel.blocks, opened: $opened, isEditing: editMode.isEditing,
                    formatters: formatters, onOpen: { addOnEditor = .edit($0) },
                    onDelete: { pendingAddOnDeletion = $0 }, onReorder: startReordering
                )
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable {
            async let services: Void = viewModel.loadAsync()
            async let extras: Void = addOns.loadAsync()
            _ = await (services, extras)
        }
    }

    @ViewBuilder
    private var notices: some View {
        // One slot (D125): a change that did not save first; a list that could not be read waits for it.
        if let message = viewModel.saveErrorMessage {
            noticeSection {
                ErrorNotice(message: message, actionTitle: "services.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("services.saveError")
            }
        } else if let message = viewModel.errorMessage {
            noticeSection {
                FailureNotice(message: message, retry: viewModel.load).accessibilityIdentifier("services.error")
            }
        } else if let message = addOns.errorMessage {
            noticeSection {
                FailureNotice(message: message, retry: addOns.load).accessibilityIdentifier("services.addOnsError")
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

    private func noticeSection(@ViewBuilder _ notice: () -> some View) -> some View {
        Section {
            notice()
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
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
            SkeletonList()
        } else if isSearching {
            searchResults
        } else {
            ForEach(sections) { section in
                ServicesBlockSection(
                    section: section, viewModel: viewModel, showsTitle: ServicesListRules.showsTitles(sections),
                    opened: $opened, isEditing: editMode.isEditing, formatters: formatters, actions: listActions
                )
            }
        }
    }

    private var searchResults: some View {
        let found = ServiceSearch.filter(viewModel.blocks.flatMap(\.services), query: query)
        return Section {
            if found.isEmpty {
                ContentUnavailableView.search(text: query).listRowBackground(Color.clear)
            }
            ForEach(found) { service in
                ServiceListRow(
                    service: service, title: title(of: service), formatters: formatters, onOpen: { open(service) },
                    onDelete: { pendingDeletion = service },
                    onSetActive: { viewModel.setActive($0, for: service) }
                )
            }
        }
    }

    private var listActions: ServicesListActions {
        ServicesListActions(
            open: open, delete: { pendingDeletion = $0 }, newService: { editor = .addInCategory($0) },
            renameCategory: { renamingCategory = $0 }, deleteCategory: { deletingCategory = $0 },
            reorder: startReordering
        )
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if editMode.isEditing {
            // Reorder ends here (L9); the corner has one control at a time.
            ToolbarItem(placement: .confirmationAction) {
                EditButton().accessibilityIdentifier("services.doneButton")
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) { addMenu }
        }
    }

    /// The one "Add" (L14, D272): a service, a package (once she has a service to make one of), an add-on or a
    /// category.
    private var addMenu: some View {
        AddMenu(identifier: "services.addButton") {
            Button { editor = .add } label: { Label { Text("services.add.service") } icon: { Image(icon: .scissors) } }
                .accessibilityIdentifier("services.add.service")
            if viewModel.services.contains(where: { !$0.isPackage }) {
                Button { packageEditor = .add } label: {
                    Label { Text("services.add.package") } icon: { Image(icon: .layers) }
                }
                .accessibilityIdentifier("services.add.package")
            }
            Button { addOnEditor = .add } label: {
                Label {
                    Text("addOns.new")
                    Text("services.add.addOn.detail")
                } icon: { Image(icon: .sparkle) }
            }
            .accessibilityIdentifier("services.add.addOn")
            Button { asksCategoryName = true } label: {
                Label { Text("services.category.name") } icon: { Image(icon: .tag) }
            }
            .accessibilityIdentifier("services.add.category")
        }
    }

    // MARK: - Actions

    private func open(_ service: Service) {
        if service.isPackage {
            packageEditor = .opening(service)
        } else {
            editor = .opening(service)
        }
    }

    private func startReordering() {
        withAnimation(reduceMotion ? nil : .default) { editMode = .active }
    }

    /// Set prices (L3, V1): every missing value on one screen.
    private func setPrices() {
        showsSetPrices = true
    }

    private func title(of service: Service) -> String {
        service.isPackage ? PackageRules.title(of: service, among: viewModel.services) : service.name
    }

    private var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}

// MARK: - Invitation

// Kept outside the struct's body so it stays within the type length rule.
extension ServicesContentView {
    private var showsInvitation: Bool { ServicesListRules.showsInvitation(viewModel.services) }

    /// The invitation's button while prices are missing; none once they were saved (V4).
    private var setPricesAction: (() -> Void)? {
        guard showsInvitation else { return nil }
        return { setPrices() }
    }
}
