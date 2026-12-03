//
//  RecordTemplateContentView.swift
//  BelloHub
//

import SwiftUI

/// 6.13 "Ficha e atendimento" (`RecordTemplateView` hands it the Services), as the approved prototype has it (D130):
/// two halves under one switch. "Ficha do cliente" holds the fields she keeps about the person ("Campos da ficha") and
/// what a new client is asked before the first visit; "Atendimento" holds what every visit asks, the fields in use
/// first and the switched-off ones after. Every field opens the one field editor (`FieldEditorSheet`); a field of hers
/// can be deleted with a swipe (asked first), any field switched off or on with the other swipe, and a row is put in
/// order by dragging it or from its menu (8B, 8H). Every change is saved at once. A native `List`, for the drag and the
/// swipe actions.
struct RecordTemplateContentView: View {
    @State var viewModel: RecordTemplateViewModel
    @State var tab: RecordTemplateTab
    @State var editor: FieldEditorMode?
    @State var pendingDeletion: RecordFieldSetting?
    @Environment(\.locale) var locale

    init(
        profile: ProfileService, services: (any AgendaRepository)? = nil, toasts: ToastService? = nil,
        tab: RecordTemplateTab = .client
    ) {
        let catalog = Self.catalog(for: InterfaceLocale.localization)
        _viewModel = State(initialValue: RecordTemplateViewModel(
            profile: profile, catalog: catalog, services: services, toasts: toasts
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
            .background(Palette.bg)
            .navigationTitle(Text("recordField.screen.title"))
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.loadAsync() }
            .onChange(of: locale) { _, new in viewModel.useCatalog(Self.catalog(for: AppLocalization(resolving: new))) }
            .belloSheet(item: $editor) { mode in
                // A new field goes to the open tab (its add row is only there); an edited one stays where it is. Read
                // from the item and the tab, not a separate @State, which the sheet's closure could see stale.
                FieldEditorSheet(mode: mode, viewModel: viewModel, place: mode.field?.place ?? tab.place)
            }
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
            if viewModel.professions.count > 1 { chipsSection }
            noticesSection
            switch tab {
            case .client:
                clientFieldsSection(for: profession)
                switchedOffSection(viewModel.switchedOffClientFields(for: profession), note: "recordField.off.client")
                intakeSection(for: profession)
            case .visit:
                inUseSection(for: profession)
                switchedOffSection(viewModel.switchedOffFields(for: profession), note: "recordTemplate.offNote")
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(Spacing.sm)
        .contentMargins(.top, Spacing.sm, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .refreshable { await viewModel.loadAsync() }
    }

    /// The switch between the two halves, with the line under it, centered, that says what the open one holds.
    private var switcherSection: some View {
        Section {
            VStack(spacing: Spacing.sm) {
                SegmentedChoiceRow(
                    title: "recordField.screen.title", selection: $tab, options: RecordTemplateTab.allCases,
                    label: { $0.title.resolved(in: locale) }, identifier: "recordTemplate.tabs", titleStyle: .menuOnly
                )
                ScreenIntro(tab.line)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("recordTemplate.intro")
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
    }

    /// One chip per profession she has, as in the setup. Only shown when she has more than one.
    private var chipsSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(viewModel.professions, id: \.self) { id in
                        Button { viewModel.select(id) } label: { Text(verbatim: viewModel.professionName(id)) }
                            .buttonStyle(.belloChip(selected: viewModel.selectedProfession == id))
                            .accessibilityAddTraits(viewModel.selectedProfession == id ? .isSelected : [])
                            .accessibilityIdentifier("recordTemplate.profession.\(id.rawValue)")
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
        }
    }

    /// A problem the screen shows (D125): a save that failed first, since it sits on what she just did; the services
    /// that did not load (the visit tab's "Aparece em") after it, behind "2 avisos".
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

    // MARK: - Shared parts

    /// A field's row: opens the editor; its swipes and long-press menu are the caller's.
    func fieldRow(_ field: RecordFieldSetting, isMovable: Bool = false) -> some View {
        Button { open(field) } label: {
            TemplateFieldRow(
                name: viewModel.name(of: field), details: viewModel.details(of: field), isMovable: isMovable
            )
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .confirmationRow(field.id)
        .accessibilityHint(Text("recordTemplate.field.hint"))
        .accessibilityIdentifier("recordTemplate.field.\(field.key)")
    }

    /// "+ Novo campo", the last row of a list of fields.
    func addFieldRow(place: RecordFieldPlace) -> some View {
        Button {
            editor = .add
        } label: {
            AddRowLabel(title: "fieldEditor.addTitle")
        }
        .buttonStyle(.belloRow)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .accessibilityIdentifier(
            place == .visit ? "recordTemplate.addFieldButton" : "recordTemplate.addClientFieldButton"
        )
    }

    /// Delete, asked first, for a field of hers.
    @ViewBuilder
    func deleteAction(_ field: RecordFieldSetting, place: SwipeDeleteButton.Place = .swipe) -> some View {
        if field.isCustom {
            SwipeDeleteButton(
                title: Text("fieldEditor.delete"), place: place,
                identifier: place == .swipe ? "recordTemplate.deleteAction.\(field.key)" : nil
            ) { pendingDeletion = field }
        }
    }

    /// Flush with the card under it, as every section title of the app.
    func sectionTitle(_ key: LocalizedStringKey) -> some View {
        SectionHeader(title: Text(key), placement: .inline)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
    }

    /// The small line under a card, in line with its title.
    func sectionNote(_ key: LocalizedStringKey) -> some View {
        Text(key).font(Typography.footnote).foregroundStyle(Palette.ink2)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: Spacing.xs, bottom: 0, trailing: Spacing.xs))
    }

    private func open(_ field: RecordFieldSetting) {
        editor = .edit(field)
    }
}

#Preview {
    NavigationStack {
        RecordTemplateContentView(profile: ProfileService(vault: VaultService(repository: nil)))
    }
}
