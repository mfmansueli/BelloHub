//
//  ClientProfileView.swift
//  BelloHub
//

import SwiftUI

/// 4.1 Client record: the center of following a client (D161). The cover (her photo or her initials on the mist, the
/// one line that matters now, her labels); the round actions Book, Register, Message and Call with the day's next step
/// in orange (`ClientRecordNextStep`, CLI-20); at most two notices; then History (one timeline, open by default),
/// Photos, About and Documents. Export, reactions, plans and editing sit in the actions menu.
struct ClientProfileView: View {
    let onOpen: (ClientsRoute) -> Void
    /// Pushes a record screen (the visit details) on the tab's stack. Defaults to nothing so a preview needs none.
    let onRecord: (RecordRoute) -> Void
    /// Presents a record sheet (incident, export, organizing photos).
    let onRecordSheet: (RecordSheet) -> Void
    /// Opens the visit flow full screen.
    let onVisitFlow: (TreatmentFlowRequest) -> Void
    /// Presents an agenda sheet (a message, a new booking).
    let onAgendaSheet: (AgendaSheet) -> Void

    @State var viewModel: ClientProfileViewModel
    @State var comparing: ComparedPhotos?
    /// She is picking two photos to compare.
    @State private var isPickingPhotos = false
    @State var viewingPhotos: PhotoViewerRequest?
    @State var postRequest: PhotoPostRequest?
    @State var about = ClientAboutSheets()
    private let vault: VaultService
    @Environment(ProfileService.self) var profile
    /// Check-ins and health forms that arrived and she has not looked at ("Para ver"); nil in previews.
    @Environment(MailboxService.self) var mailbox: MailboxService?
    @Environment(MainNavigation.self) var navigation: MainNavigation?
    @Environment(ToastService.self) var toasts: ToastService?
    @Environment(\.photoProcessing) private var photoProcessing
    /// Whether she has a booking link, for "Send your booking link"; nil in previews.
    @Environment(BookingSetupService.self) var bookingSetup: BookingSetupService?
    /// Her form links and the answers not reviewed yet (FORMS-B/C); nil in previews.
    @Environment(FormLinkService.self) var formLinkService: FormLinkService?
    @Environment(FormResponseService.self) var formResponseService: FormResponseService?
    /// Her forms' versions, to read each answer against its own (FORMS-C); nil in previews.
    @Environment(FormsService.self) var formsService: FormsService?
    @Environment(\.locale) var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    /// Who has a photo, for the cover; nil in previews.
    @Environment(AvatarPhotoService.self) var photos: AvatarPhotoService?
    /// The bar takes her small photo, her name and Register once the cover has left the screen (C8).
    @State var isCoverVisible = true
    /// The section on screen has nothing in it, so it sits on the mist (E1).
    @State var isPartEmpty = false
    /// The bar's height plus how far she pulls the page down: the cover's photo reaches the top edge behind both.
    @State var coverReach: CGFloat = 0
    /// The height a section needs so its switcher can reach the top of the screen, also with little in it (14N).
    @State var sectionHeight: CGFloat = 0
    /// The tabs went under the bar, so a copy stays in the thin bar (`RecordSectionsPin`).
    @State var areSectionsPinned = false
    /// The top of the tabs in the page, in the scroll view's space.
    @State var sectionsTop = CGFloat.infinity
    /// The page's top inset while the tabs are in the page: the line where they pin.
    @State var barBottom: CGFloat = 0
    static let sectionsID = "clientProfile.sections"
    /// Where the chosen section starts, under the pinned tabs.
    static let sectionStartID = "clientProfile.sectionStart"
    /// How much of the cover still on screen counts as showing the name.
    private static let coverShare = 0.35

    init(
        clientID: UUID, section: ClientRecordSection = .history, vault: VaultService, profile: ProfileService,
        onOpen: @escaping (ClientsRoute) -> Void,
        onRecord: @escaping (RecordRoute) -> Void = { _ in },
        onRecordSheet: @escaping (RecordSheet) -> Void = { _ in },
        onVisitFlow: @escaping (TreatmentFlowRequest) -> Void = { _ in },
        onAgendaSheet: @escaping (AgendaSheet) -> Void = { _ in }
    ) {
        let viewModel = ClientProfileViewModel(clientID: clientID, vault: vault, profile: profile)
        viewModel.section = section
        _viewModel = State(initialValue: viewModel)
        self.vault = vault
        self.onOpen = onOpen
        self.onRecord = onRecord
        self.onRecordSheet = onRecordSheet
        self.onVisitFlow = onVisitFlow
        self.onAgendaSheet = onAgendaSheet
    }

    var body: some View {
        content
            .onPreferenceChange(RecordEmptyPart.self) { isPartEmpty = $0 }
            .background { page }
            .environment(\.isOnMist, viewModel.snapshot.map(showsMist) ?? true)
            .navigationTitle(Text(verbatim: isCoverVisible ? "" : viewModel.snapshot?.client.name ?? ""))
            .navigationBarTitleDisplayMode(.inline)
            // The status bar is light over a photo, whose top is shaded in both appearances.
            .toolbarColorScheme(isOverPhoto ? .dark : nil, for: .navigationBar)
            .toolbar {
                if let snapshot = viewModel.snapshot {
                    coverBar(snapshot)
                    ToolbarItem(placement: .topBarTrailing) { actionsMenu }
                }
            }
            .task { viewModel.startListening() }
            .onAppear {
                guard let asked = navigation?.takeClientsSection() else { return }
                viewModel.section = asked.section
                viewModel.highlightedField = asked.fieldKey
            }
            .onChange(of: answersRevision) { viewModel.refresh() }
            .belloSheet(item: $comparing) { pair in
                PhotoCompareSheet(
                    first: pair.first, second: pair.second, formatters: formatters, load: viewModel.fullPhoto(for:),
                    onChooseOthers: viewModel.timeline.photos.count > 2 ? { isPickingPhotos = true } : nil
                )
            }
            .belloFullScreenCover(item: $viewingPhotos) { request in PhotoViewerView(request: request) }
            .belloFullScreenCover(item: $postRequest) { request in PhotoPostView(request: request) }
            .modifier(ClientAboutPresenter(
                sheets: $about, viewModel: viewModel, vault: vault, toasts: toasts, formatters: formatters,
                actions: aboutActions(clientID: viewModel.clientID)
            ))
            .alert(Text("clientProfile.call.failedTitle"), isPresented: callFailed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text("clientProfile.call.failedMessage")
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let snapshot = viewModel.snapshot {
            overview(snapshot)
        } else if viewModel.isMissing {
            // A deleted or merged client leaves nothing to do here: the one step is back where she came from (FT-11).
            EmptyState(
                icon: .user, title: Text("clientProfile.missing.title"), message: Text("clientProfile.missing.message"),
                actions: [
                    .primary(Text("clientProfile.missing.back"), id: "clientProfile.missing.backButton") { dismiss() }
                ]
            )
            .accessibilityIdentifier("clientProfile.missing")
            .centeredOnScreen()
        } else if let message = viewModel.errorMessage {
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text(message),
                actions: [
                    .primary(
                        Text("clientProfile.error.retry"), id: "clientProfile.retryButton", action: viewModel.refresh
                    )
                ]
            )
            .accessibilityIdentifier("clientProfile.error")
            .centeredOnScreen()
        } else {
            ClientCoverSkeleton()
        }
    }

    @ViewBuilder
    private var page: some View {
        if let snapshot = viewModel.snapshot {
            if showsMist(snapshot) {
                MistBackdrop(pair: pageMist(snapshot))
            } else {
                Palette.bg.ignoresSafeArea()
            }
        } else {
            MistBackdrop()
        }
    }

    private var isOverPhoto: Bool {
        isCoverVisible && viewModel.snapshot.map { photos?.hasPhoto($0.client.id) == true } == true
    }

    // MARK: - Overview

    private func overview(_ snapshot: ClientProfileSnapshot) -> some View {
        let now = Date()
        return ScrollViewReader { proxy in
            ScrollView {
                // Outside the stagger: a rising cover would show the page above its photo.
                cover(snapshot, now: now)
                    .onScrollVisibilityChange(threshold: Self.coverShare) { isCoverVisible = $0 }
                StaggeredStack(spacing: Spacing.md) {
                    coverActions(snapshot)
                    coverNotices(snapshot, now: now)
                    pageSections
                    section(snapshot, now: now)
                        .motionSwap(viewModel.section)
                        .frame(minHeight: viewModel.section == .history ? nil : sectionHeight, alignment: .top)
                        .id(Self.sectionStartID)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.sm)
                .padding(.bottom, Spacing.xl)
            }
            // The thin bar keeps the tabs once they scroll under it (D161, FC-08): a bar of the scroll view, so the
            // system's top edge covers it and the navigation bar as one.
            .safeAreaBar(edge: .top, spacing: 0) { barSections }
            .refreshable { await viewModel.refreshAsync() }
            .accessibilityIdentifier("clientProfile.overview")
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                max(geometry.contentInsets.top, -geometry.contentOffset.y)
            } action: { _, reach in
                coverReach = reach
            }
            .onScrollGeometryChange(for: PageFrame.self) { geometry in
                PageFrame(
                    height: geometry.containerSize.height, top: geometry.contentInsets.top,
                    bottom: geometry.contentInsets.bottom
                )
            } action: { _, frame in
                measure(frame)
            }
            .onChange(of: viewModel.newFirstRequests) { showSections(proxy) }
            // A section she picks takes the screen: its switcher goes to the top (14B, 14C, 2B).
            .onChange(of: viewModel.section) { showSections(proxy) }
        }
    }

    @ViewBuilder
    private func section(_ snapshot: ClientProfileSnapshot, now: Date) -> some View {
        let clientID = snapshot.client.id
        switch viewModel.section {
        case .history:
            RecordTimelineSection(
                items: viewModel.timelineItems(
                    messages: mailbox?.messages ?? [], imports: mailbox?.imports ?? [], answers: formAnswers,
                    links: formLinks
                ),
                next: snapshot.nextAppointment, unlinkedPhotos: viewModel.timeline.unlinkedPhotos,
                filter: Binding(get: { viewModel.timelineFilter }, set: { viewModel.chooseFilter($0) }),
                newFirst: viewModel.showsNewFirst, formatters: formatters, now: now,
                actions: timelineActions(clientID: clientID), loadThumbnail: viewModel.thumbnail(for:)
            )
        case .photos:
            ClientPhotosSection(
                timeline: viewModel.timeline, sessions: viewModel.photoSessions, formatters: formatters, now: now,
                hasConsent: PhotoConsentRules.latestPhotoConsent(snapshot.consents) != nil,
                loadThumbnail: viewModel.thumbnail(for:), actions: photosActions, isPicking: $isPickingPhotos
            )
        case .info:
            ClientInfoSection(
                snapshot: snapshot, aboutRows: viewModel.aboutRows(formatters: formatters, locale: locale),
                highlightedField: viewModel.highlightedField, formatters: formatters,
                aboutActions: aboutActions(clientID: clientID), onEditDetails: { onOpen(.edit(clientID: clientID)) },
                onOpenPlan: { onOpen(.sessionPlan(clientID: clientID, planID: $0.id)) }
            )
        case .documents:
            ClientDocumentsSection(
                forms: snapshot.forms, formatters: formatters,
                health: ClientHealthViewModel(
                    clientID: clientID, repository: vault.repository, records: vault.repository, profile: profile,
                    photos: photoProcessing, locale: locale, toasts: toasts
                ),
                newFormIDs: newFormIDs, links: formLinks, answers: formAnswers,
                actions: documentActions(clientID: clientID)
            )
        }
    }

    // MARK: - Helpers

    func openVisit(_ visit: VisitSummary) {
        onRecord(.visit(recordID: visit.id))
    }

    private var callFailed: Binding<Bool> {
        Binding(get: { viewModel.callFailed }, set: { if !$0 { viewModel.dismissCallFailure() } })
    }

    var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}

// MARK: - Actions menu

private extension ClientProfileView {
    var actionsMenu: some View {
        let clientID = viewModel.clientID
        return ClientRecordActionsMenu(
            onEdit: { onOpen(.edit(clientID: clientID)) },
            onBook: { onAgendaSheet(.newAppointment(clientID: clientID, startsAt: nil)) },
            onNewPlan: { onOpen(.sessionPlan(clientID: clientID, planID: nil)) },
            onMessage: viewModel.canCall ? nil : {
                onAgendaSheet(.clientMessage(.init(clientID: clientID, kind: .general)))
            },
            onSendForm: sendForm,
            onSendBookingLink: viewModel.snapshot.flatMap { step($0).offersBookingLink ? {
                onAgendaSheet(.clientMessage(.init(clientID: clientID, kind: .bookingLink)))
            } : nil },
            onIncident: { onRecordSheet(.incident(clientID: clientID, appointmentID: nil)) },
            onExport: { onRecordSheet(.exportRecord(clientID: clientID)) }
        )
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NavigationStack {
            ClientProfileView(clientID: world.seeded.ana, vault: world.vault, profile: world.profile, onOpen: { _ in })
        }
    }
}
#endif
