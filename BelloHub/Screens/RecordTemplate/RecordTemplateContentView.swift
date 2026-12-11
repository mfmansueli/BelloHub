//
//  RecordTemplateContentView.swift
//  BelloHub
//

import SwiftUI

/// What to record (More canvas items 19 to 26, MR-C2 to C16; D292-D296): one place for the record. The two moments
/// sit in the segmented control ("About the client", "After the visit"); each row is one thing she writes, the
/// profession's, hers and the app's own, in the order the record and Register visit show them, with a status line
/// that says how she answers and how many suggestions it has. Tapping a row opens that thing's one sheet (its
/// suggestions inside; Saved options and Products are gone as screens). Add sits in the corner and adds to the moment
/// chosen. The switched-off fields wait under "Off"; a switch and Delete are on the row's swipes and long press, the
/// order in the long press. Every change from the list is saved at once; a sheet saves with Save in its corner.
struct RecordTemplateContentView: View {
    @State var viewModel: RecordTemplateViewModel
    @State var tab: RecordTemplateTab
    @State var editor: ThingSheetMode?
    @State var pendingDeletion: RecordFieldSetting?
    @Environment(\.locale) var locale

    init(
        profile: ProfileService, services: (any AgendaRepository)? = nil, toasts: ToastService? = nil,
        options: OptionCatalogService? = nil, repository: (any ClientRecordRepository)? = nil,
        tab: RecordTemplateTab = .client
    ) {
        let catalog = Self.catalog(for: InterfaceLocale.localization)
        _viewModel = State(initialValue: RecordTemplateViewModel(
            profile: profile, catalog: catalog, services: services, toasts: toasts, options: options,
            products: repository, usage: repository
        ))
        _tab = State(initialValue: tab)
    }

    /// The field names of the interface language. A catalog that cannot be read leaves the standard fields showing
    /// their keys instead of blocking the screen.
    private static func catalog(for localization: AppLocalization) -> ProfessionCatalog {
        (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
    }

    var body: some View {
        content
            .screenMist()
            .navigationTitle(Text("recordField.screen.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { addButton }
            .task { await viewModel.loadAsync() }
            .onChange(of: locale) { _, new in viewModel.useCatalog(Self.catalog(for: AppLocalization(resolving: new))) }
            .belloSheet(item: $editor) { mode in ThingSheet(mode: mode, viewModel: viewModel) }
            .fieldDeletionDialog(
                $pendingDeletion, anchor: .row, name: viewModel.name(of:),
                onSwitchOff: { field in viewModel.setField(field.key, on: false) },
                onConfirm: { field in Task { await viewModel.deleteField(field.key) } }
            )
    }

    @ViewBuilder
    private var content: some View {
        if let profession = viewModel.selectedProfession {
            list(for: profession)
        } else {
            // Only while her workspace is not read yet (no profession): reading again is the one thing to do here.
            EmptyState(
                icon: .sliders, title: "recordTemplate.empty.title", message: "recordTemplate.empty.message",
                actions: [
                    .primary(Text("bookingSetup.retry"), id: "recordTemplate.empty.retryButton", action: viewModel.load)
                ]
            )
            .accessibilityIdentifier("recordTemplate.empty")
            .centeredOnScreen()
        }
    }

    // MARK: - List

    private func list(for profession: ProfessionID) -> some View {
        List {
            switcherSection
            if viewModel.professions.count > 1 { professionSection(profession) }
            if viewModel.isFirstTime { firstTimeSection }
            noticesSection
            thingsSection(for: profession)
            switchedOffSection(for: profession)
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(Spacing.sm)
        .contentMargins(.top, Spacing.sm, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
    }

    /// Add, one word in the corner (rule 4): a new thing of the moment the segmented control shows (item 26).
    @ToolbarContentBuilder
    private var addButton: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button { editor = .add(tab.place) } label: { Text("common.add") }
                .disabled(!canAdd)
                .accessibilityIdentifier("recordTemplate.addButton")
        }
    }

    private var canAdd: Bool {
        viewModel.selectedProfession.map { viewModel.canAddField(for: $0, place: tab.place) } ?? false
    }

    /// The two moments (D187's segmented control).
    private var switcherSection: some View {
        Section {
            SegmentedChoiceRow(
                title: "recordField.screen.title", selection: $tab, options: RecordTemplateTab.allCases,
                label: { $0.title.resolved(in: locale) }, identifier: "recordTemplate.tabs", titleStyle: .menuOnly
            )
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
    }

    /// Which of her professions the rows are for: one row with a native menu, only when she has more than one.
    private func professionSection(_ selected: ProfessionID) -> some View {
        Section {
            MenuRow(
                title: "account.field.profession",
                selection: Binding(get: { selected }, set: { viewModel.select($0) }),
                value: viewModel.professionName(selected)
            ) {
                ForEach(viewModel.professions, id: \.self) { id in
                    Text(verbatim: viewModel.professionName(id)).tag(id)
                        .accessibilityIdentifier("recordTemplate.profession.\(id.rawValue)")
                }
            }
            .accessibilityIdentifier("recordTemplate.profession")
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        }
    }

    /// MR-C12: on the first visit, one line says the rows came with her profession; it goes with her first change.
    private var firstTimeSection: some View {
        Section {
            InlineNotice(style: .info, title: "recordField.firstTime")
                .accessibilityIdentifier("recordTemplate.firstTime")
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
        }
    }

    /// A problem the screen shows (D125): a save that failed first, since it sits on what she just did; the services
    /// that did not load (After the visit's "Shows in") after it, behind "2 notices".
    private enum Notice: Identifiable {
        case save(String)
        case services(String)

        var id: String {
            switch self {
            case .save: "save"
            case .services: "services"
            }
        }
    }

    private var notices: [Notice] {
        [
            viewModel.errorMessage.map(Notice.save),
            tab == .visit ? viewModel.servicesErrorMessage.map(Notice.services) : nil
        ].compactMap { $0 }
    }

    @ViewBuilder
    private var noticesSection: some View {
        if !notices.isEmpty {
            Section {
                NoticeStack(notices: notices, identifier: "recordTemplate.notices") { notice($0) }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }
        }
    }

    @ViewBuilder
    private func notice(_ notice: Notice) -> some View {
        switch notice {
        case .save(let message):
            ErrorNotice(message: message, actionTitle: "recordTemplate.dismiss", action: viewModel.dismissError)
                .accessibilityIdentifier("recordTemplate.error")
        case .services(let message):
            ErrorNotice(message: message, actionTitle: "bookingSetup.retry", action: viewModel.reloadServices)
                .accessibilityIdentifier("recordTemplate.servicesError")
        }
    }

    // MARK: - Rows

    /// Every thing the moment asks, in the record's order; her fields can be put in order from the long press.
    private func thingsSection(for profession: ProfessionID) -> some View {
        let rows = viewModel.rows(for: tab.place, profession: profession)
        let fields = rows.compactMap { thing -> RecordFieldSetting? in
            if case .field(let field) = thing { field } else { nil }
        }
        return Section {
            ForEach(rows) { thing in
                if case .field(let field) = thing, let index = fields.firstIndex(of: field) {
                    thingRow(thing, isMovable: fields.count > 1)
                        .swipeActions(edge: .leading) { switchAction(field) }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(field) }
                        .reorderActions(
                            index: index, count: fields.count,
                            move: { viewModel.moveFields(fields, from: $0, to: $1) },
                            rowActions: {
                                switchAction(field)
                                deleteAction(field, place: .menu)
                            }
                        )
                } else if case .builtIn(let builtIn) = thing, builtIn.canSwitchOff {
                    thingRow(thing)
                        .swipeActions(edge: .leading) { thingSwitchAction(builtIn, isOn: true) }
                        .contextMenu { thingSwitchAction(builtIn, isOn: true) }
                } else {
                    thingRow(thing)
                }
            }
        } footer: {
            if !canAdd { sectionNote("recordTemplate.limit") }
        }
    }

    /// "Off": the fields the record no longer asks; what was written stays (the footer says so).
    @ViewBuilder
    private func switchedOffSection(for profession: ProfessionID) -> some View {
        let rows = viewModel.switchedOffRows(for: tab.place, profession: profession)
        if !rows.isEmpty {
            Section {
                ForEach(rows) { thing in
                    if case .field(let field) = thing {
                        thingRow(thing)
                            .swipeActions(edge: .leading) { switchAction(field) }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) { deleteAction(field) }
                            .contextMenu {
                                switchAction(field)
                                deleteAction(field, place: .menu)
                            }
                    } else if case .builtIn(let builtIn) = thing {
                        thingRow(thing)
                            .swipeActions(edge: .leading) { thingSwitchAction(builtIn, isOn: false) }
                            .contextMenu { thingSwitchAction(builtIn, isOn: false) }
                    }
                }
            } header: {
                SectionHeader("recordTemplate.section.off", placement: .inline)
                    .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
            } footer: {
                sectionNote(tab == .client ? "recordField.off.client" : "recordTemplate.offNote")
            }
        }
    }

    /// A thing's row: opens its sheet; one with nothing to change is a plain row.
    @ViewBuilder
    private func thingRow(_ thing: RecordThing, isMovable: Bool = false) -> some View {
        let row = TemplateFieldRow(
            name: viewModel.name(of: thing), details: viewModel.details(of: thing), isMovable: isMovable,
            opensSheet: opensSheet(thing)
        )
        Group {
            if opensSheet(thing) {
                Button { editor = ThingSheetMode(thing) } label: { row }
                    .buttonStyle(.belloRow)
                    .accessibilityHint(Text("recordTemplate.field.hint"))
            } else {
                row
            }
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .confirmationRow(thing.id)
        .accessibilityIdentifier("recordTemplate.field.\(thing.key)")
    }

    private func opensSheet(_ thing: RecordThing) -> Bool {
        if case .builtIn(let builtIn) = thing { builtIn.opensSheet } else { true }
    }

    /// "Switch off" or "Switch on": the quick way, without opening the sheet (rule 6: the switch lives in the sheet).
    private func switchAction(_ field: RecordFieldSetting) -> some View {
        Button { viewModel.setField(field.key, on: !field.isOn) } label: {
            Label {
                Text(field.isOn ? "recordTemplate.switchOff" : "recordTemplate.switchOn")
            } icon: {
                Image(icon: .power)
            }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("recordTemplate.switchAction.\(field.key)")
    }

    /// The same switch for one of the app's own things of the visit (D336).
    private func thingSwitchAction(_ thing: BuiltInThing, isOn: Bool) -> some View {
        Button { viewModel.setThing(thing, on: !isOn) } label: {
            Label {
                Text(isOn ? "recordTemplate.switchOff" : "recordTemplate.switchOn")
            } icon: {
                Image(icon: .power)
            }
        }
        .tint(SwipePalette.neutral)
        .accessibilityIdentifier("recordTemplate.switchAction.\(thing.rawValue)")
    }

    /// Delete, asked first, for a field of hers.
    @ViewBuilder
    private func deleteAction(_ field: RecordFieldSetting, place: SwipeDeleteButton.Place = .swipe) -> some View {
        if field.isCustom {
            SwipeDeleteButton(
                title: Text("fieldEditor.delete"), place: place,
                identifier: place == .swipe ? "recordTemplate.deleteAction.\(field.key)" : nil
            ) { pendingDeletion = field }
        }
    }

    /// The small line under a card, in line with its title.
    private func sectionNote(_ key: LocalizedStringKey) -> some View {
        Text(key).font(Typography.footnote).foregroundStyle(Palette.ink2)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: Spacing.xs, bottom: 0, trailing: Spacing.xs))
    }
}

#Preview {
    NavigationStack {
        RecordTemplateContentView(profile: ProfileService(vault: VaultService(repository: nil)))
    }
}
