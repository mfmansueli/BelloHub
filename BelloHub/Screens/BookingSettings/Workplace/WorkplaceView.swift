//
//  WorkplaceView.swift
//  BelloHub
//

import SwiftUI

/// "Where you see clients", pushed from Booking settings (owner, 2026-10-11: the confirmation should say where the
/// place is; D115: the same choices as the setup). Her place, home visits or both, as cards; for her place the address
/// (searched, or typed in four plain fields) with an optional "how to find us" note, who may see it (only clients with
/// a confirmed booking, the default, or also the booking page) and a live preview with the two map links; for home
/// visits the area she covers. Saved with Save, the address removed with Remove; both publish with her page.
struct WorkplaceView: View {
    @State private var viewModel: WorkplaceViewModel
    @State private var confirmsRemove = false
    @State private var showsAddressSearch = false

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy

    init(editor: BookingSetupEditor, businessRegion: String, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: WorkplaceViewModel(
            editor: editor, businessRegion: businessRegion, toasts: toasts
        ))
    }

    private var countries: [String] {
        WorkplaceCountries.codes(businessRegion: viewModel.businessRegion, locale: locale)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message, actionTitle: "bookingSetup.dismiss", action: viewModel.dismissError)
                        .accessibilityIdentifier("workplace.saveError")
                }
                WorkplaceModeCards(selection: viewModel.mode, identifierPrefix: "workplace") { viewModel.mode = $0 }
                if viewModel.mode.hasPlace {
                    addressSection
                    visibilitySection
                    previewSection
                }
                if viewModel.mode.visitsHomes {
                    ServiceAreaField(text: $viewModel.serviceArea, identifier: "workplace.areaField")
                }
                actions
                if viewModel.mode.hasPlace { FooterNote(text: "workplace.footer", icon: .lock) }
            }
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: viewModel.mode)
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg)
        .navigationTitle(Text("workplace.where.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.appear() }
        .belloSheet(isPresented: $showsAddressSearch) {
            AddressSearchSheet(regionCode: viewModel.countryCode) { viewModel.fill($0) }
        }
    }

    // MARK: - Sections

    private var addressSection: some View {
        SettingsSection(title: "workplace.section.address") {
            WorkplaceAddressRow(location: nil, title: nil, note: nil, identifierPrefix: "workplace") {
                showsAddressSearch = true
            }
            BelloTextField(
                title: "workplace.street", text: $viewModel.street, prompt: "workplace.street.prompt",
                identifier: "workplace.streetField"
            )
            .textContentType(.fullStreetAddress)
            BelloTextField(
                title: "workplace.postalCode", text: $viewModel.postalCode, identifier: "workplace.postalCodeField"
            )
            .textContentType(.postalCode)
            BelloTextField(title: "workplace.city", text: $viewModel.city, identifier: "workplace.cityField")
                .textContentType(.addressCity)
            countryRow
            BelloNoteField(
                title: Text("workplace.directions"), text: $viewModel.directions, prompt: "workplace.directions.prompt",
                identifier: "workplace.directionsField"
            )
            if viewModel.isTooLong {
                Text("workplace.tooLong").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("workplace.tooLong")
            }
        }
    }

    /// About 250 countries (D108): a row that pushes the searchable list, her business region first.
    private var countryRow: some View {
        ChoiceLink(
            title: LocalizedStringResource("workplace.country"),
            value: WorkplaceCountries.name(viewModel.countryCode, locale: locale),
            identifier: "workplace.countryPicker"
        ) {
            countryList
        }
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
    }

    private var countryList: some View {
        ChoiceListView(
            title: LocalizedStringResource("workplace.country"),
            options: countries.map { ChoiceOption(id: $0, title: WorkplaceCountries.name($0, locale: locale)) },
            selection: .single(Binding(
                get: { viewModel.countryCode },
                set: { code in if let code { viewModel.countryCode = code } }
            )),
            idPrefix: "workplace.country"
        )
    }

    private var visibilitySection: some View {
        SettingsSection(title: "workplace.section.visibility") {
            ForEach(LocationVisibility.allCases) { option in
                ChoiceCard(
                    title: String(localized: option.title.localized(in: locale)),
                    subtitle: String(localized: option.detail.localized(in: locale)),
                    isSelected: viewModel.visibility == option,
                    identifier: "workplace.visibility.\(option.rawValue)"
                ) { viewModel.visibility = option }
            }
        }
    }

    private var previewSection: some View {
        SettingsSection(title: "workplace.section.preview") {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if let lines = viewModel.previewLines {
                    Label {
                        VStack(alignment: .leading, spacing: Spacing.xxs) {
                            ForEach(lines, id: \.self) { line in
                                Text(verbatim: line).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                            }
                            if let directions = viewModel.previewDirections {
                                Text(verbatim: directions).font(Typography.meta).foregroundStyle(Palette.ink2)
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(icon: .mapPin).foregroundStyle(Palette.roseText)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("workplace.preview.address")
                    mapLinks
                } else {
                    Text("workplace.preview.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("workplace.preview.empty")
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        }
    }

    /// Both links open the map app or page from the text alone, the same links the client gets.
    @ViewBuilder
    private var mapLinks: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.lg) { mapLinkButtons }
            VStack(alignment: .leading, spacing: Spacing.xs) { mapLinkButtons }
        }
    }

    @ViewBuilder
    private var mapLinkButtons: some View {
        if let apple = viewModel.appleMapsURL {
            Link(destination: apple) { Text("workplace.map.apple") }
                .buttonStyle(.belloLink)
                .accessibilityHint(Text("workplace.map.hint"))
                .accessibilityIdentifier("workplace.map.apple")
        }
        if let google = viewModel.googleMapsURL {
            Link(destination: google) { Text("workplace.map.google") }
                .buttonStyle(.belloLink)
                .accessibilityHint(Text("workplace.map.hint"))
                .accessibilityIdentifier("workplace.map.google")
        }
    }

    private var actions: some View {
        VStack(spacing: Spacing.row) {
            Button { viewModel.save() } label: {
                Text(viewModel.isSaved ? "workplace.saved" : "workplace.save")
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isSaving)
            // canSave is false while saving too; the loading button keeps its color instead of greying out.
            .disabled(!viewModel.canSave && !viewModel.isSaving)
            .accessibilityIdentifier("workplace.saveButton")
            if viewModel.stored != nil && viewModel.mode.hasPlace {
                Button(role: .destructive) { confirmsRemove = true } label: { Text("workplace.remove") }
                    .buttonStyle(.belloDestructive)
                    .accessibilityIdentifier("workplace.removeButton")
                    .anchoredConfirmation(Text("workplace.remove.confirmTitle"), isPresented: $confirmsRemove) {
                        Button("workplace.remove.confirm", role: .destructive) { viewModel.remove() }
                            .accessibilityIdentifier("workplace.removeConfirmButton")
                        Button("common.cancel", role: .cancel) {}
                    } message: {
                        Text("workplace.remove.confirmMessage")
                    }
            }
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    NavigationStack {
        WorkplaceView(editor: BookingSetupEditor(service: BookingSetupService(vault: vault)), businessRegion: "BR")
    }
}
#endif
