//
//  WorkplaceView.swift
//  BelloHub
//

import SwiftUI

/// "Where you see clients", pushed from Booking settings (owner, 2026-10-11: the confirmation should say where the
/// place is; D115: the same choices as the setup). Her place, home visits or both, as a checked list; for her place the
/// address (one row that opens the system address search) with an optional "how to get there" note, who may see it
/// (only clients with a confirmed booking, the default, or also the booking page) and a live preview with the two map
/// links; for home visits the area she covers. A pushed form on the mist with Save in the corner, dimmed until a
/// change, Back turning into Cancel (MR-B9, D271); the address removed with Remove at the end; both publish with her
/// page.
struct WorkplaceView: View {
    @State private var viewModel: WorkplaceViewModel
    @State private var confirmsRemove = false
    @State private var showsAddressSearch = false

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(editor: BookingSetupEditor, businessRegion: String, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: WorkplaceViewModel(
            editor: editor, businessRegion: businessRegion, toasts: toasts
        ))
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
                if viewModel.mode.hasPlace { FooterNote(text: "workplace.footer", icon: .lock) }
                if viewModel.stored != nil && viewModel.mode.hasPlace { removeButton }
            }
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: viewModel.mode)
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenMist()
        .navigationTitle(Text("workplace.where.title"))
        .navigationBarTitleDisplayMode(.inline)
        .editorToolbar(
            hasChanges: viewModel.hasChanges, canSave: viewModel.canSave, isSaving: viewModel.isSaving,
            presentation: .pushed, idPrefix: "workplace", onSave: viewModel.save
        )
        .onAppear { viewModel.appear() }
        .belloSheet(isPresented: $showsAddressSearch) {
            AddressSearchSheet(regionCode: viewModel.countryCode) { viewModel.fill($0) }
        }
    }

    // MARK: - Sections

    /// One card (MR-B9): the address row, which opens the system address search (the street, and the postal code and
    /// city under it), and "How to get there" typed in place.
    private var addressSection: some View {
        SettingsSection(title: "workplace.section.address") {
            ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                Button { showsAddressSearch = true } label: {
                    SettingsRow(
                        icon: .search, area: .agenda,
                        title: viewModel.street.isEmpty
                            ? Text("workplace.address.search") : Text(verbatim: viewModel.street),
                        subtitle: viewModel.addressDetail.map { Text(spoken: $0, locale: locale) }, showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("workplace.addressSearchButton")
                directionsRow
            }
            .environment(\.isOnMist, false)
            if viewModel.isTooLong {
                Text("workplace.tooLong").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("workplace.tooLong")
            }
        }
    }

    /// "How to get there" beside what she types; the words go above the field at the accessibility sizes.
    private var directionsRow: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xxs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
        return layout {
            Text("workplace.directions").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            InlineTextField(
                text: $viewModel.directions, label: Text("workplace.directions"),
                prompt: Text("workplace.directions.prompt"), style: .plain, identifier: "workplace.directionsField"
            )
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.xxs)
    }

    private var visibilitySection: some View {
        SettingsSection(title: "workplace.section.visibility") {
            InlineChoiceList(
                options: LocationVisibility.allCases, isSelected: { $0 == viewModel.visibility },
                title: { Text($0.title.localized(in: locale)) }, subtitle: { Text($0.detail.localized(in: locale)) },
                identifier: { "workplace.visibility.\($0.rawValue)" }, onSelect: { viewModel.visibility = $0 }
            )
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

    /// "Remove address" stays at the end, with today's confirmation (MR-B9).
    private var removeButton: some View {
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

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    NavigationStack {
        WorkplaceView(editor: BookingSetupEditor(service: BookingSetupService(vault: vault)), businessRegion: "BR")
    }
}
#endif
