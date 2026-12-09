//
//  ClientProfileView.swift
//  BelloHub
//

import SwiftUI

/// 4.1 Client record: the center of following a client (D161). The cover (her photo or her initials on the mist, the
/// one line that matters now, her labels); the round actions Book, Register, Message and Call with the day's next step
/// in orange (`ClientRecordNextStep`, CLI-20); at most two notices; then History (one timeline, open by default),
/// Photos, About and Documents. A tap on a tab folds the top away and parks the tabs under the bar, the same place for
/// every tab (D175). Message, Call, export, reactions, plans and editing sit in the actions menu.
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
    /// A30 (D237): set right after she saved this client in the app: the health form step shows until she sends or
    /// puts it away, which calls it.
    let onHealthFormStep: (() -> Void)?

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
    @Environment(\.motionPolicy) private var motionPolicy
    /// Who has a photo, for the cover; nil in previews.
    @Environment(AvatarPhotoService.self) var photos: AvatarPhotoService?
    /// The bar takes her small photo, her name, her allergy and Register once the cover has left the screen (C8, D175).
    @State var isCoverVisible = true
    /// The section on screen has nothing in it, so it sits on the mist (E1).
    @State var isPartEmpty = false
    /// The bar's height plus how far she pulls the page down: the cover's photo reaches the top edge behind both.
    @State var coverReach: CGFloat = 0
    /// The page between the bars and the tab picker's own height: every tab is at least the page under the parked
    /// picker, so a tap on any tab parks it at the same place (D175, `RecordTabFold`).
    @State private var visibleHeight: CGFloat = 0
    @State private var pickerHeight: CGFloat = 0
    private static let sectionsID = "clientProfile.sections"
    /// The parked picker stays this far under the bar, clear of its soft edge. Measured on an iPhone 17 simulator
    /// (2026-12-05): the tab names were grey and blurred against the bar and at 8 pt, and as sharp as mid-page from
    /// 16 pt.
    private static let pickerGap = Spacing.md
    private static let sectionSpacing = Spacing.md
    private static let pageBottom = Spacing.xl
    /// How much of the cover still on screen counts as showing the name.
    private static let coverShare = 0.35

    init(
        clientID: UUID, section: ClientRecordSection = .history, vault: VaultService, profile: ProfileService,
        onOpen: @escaping (ClientsRoute) -> Void,
        onRecord: @escaping (RecordRoute) -> Void = { _ in },
        onRecordSheet: @escaping (RecordSheet) -> Void = { _ in },
        onVisitFlow: @escaping (TreatmentFlowRequest) -> Void = { _ in },
        onAgendaSheet: @escaping (AgendaSheet) -> Void = { _ in },
        onHealthFormStep: (() -> Void)? = nil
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
        self.onHealthFormStep = onHealthFormStep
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

    /// A30 (D237): "Send health form" for a client she just saved, on her record's first screen.
    @ViewBuilder
    private func healthFormStep(_ snapshot: ClientProfileSnapshot) -> some View {
        if let onHealthFormStep {
            HealthFormNextStepCard(
                firstName: snapshot.client.firstName, identifierPrefix: "clientProfile",
                onSend: {
                    onAgendaSheet(.clientMessage(ClientMessageRequest(
                        clientID: viewModel.clientID, kind: .healthForm(appointmentID: nil)
                    )))
                    onHealthFormStep()
                },
                onLater: onHealthFormStep
            )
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
                StaggeredStack(spacing: Self.sectionSpacing) {
                    coverActions(snapshot)
                    healthFormStep(snapshot)
                    coverNotices(snapshot, now: now)
                    photoOfferLine(snapshot)
                    // Parked a little below the bar, clear of the soft edge (`RecordTabFold.parkShare`).
                    ClientRecordSectionPicker(selection: $viewModel.section)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pickerHeight = $0 }
                        .id(Self.sectionsID)
                    section(snapshot, now: now)
                        .motionSwap(viewModel.section)
                        // The tab keeps its own height and the space stays below it. Without this the tab's minimum
                        // height went to the timeline's rails, and a short History showed a long empty line between
                        // the next booking and the visit under it.
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: tabMinHeight, alignment: .top)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.sm)
                .padding(.bottom, Self.pageBottom)
            }
            .refreshable { await viewModel.refreshAsync() }
            .accessibilityIdentifier("clientProfile.overview")
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                max(geometry.contentInsets.top, -geometry.contentOffset.y)
            } action: { _, reach in
                coverReach = reach
            }
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                RecordTabFold.visibleHeight(
                    scrollHeight: geometry.visibleRect.height, topInset: geometry.contentInsets.top,
                    bottomInset: geometry.contentInsets.bottom
                )
            } action: { _, height in
                visibleHeight = height
            }
            .onChange(of: viewModel.newFirstRequests) { showSections(proxy) }
            // A tab she picks folds the top away: the picker parks under the bar, the same place for every tab (D175).
            .onChange(of: viewModel.section) { showSections(proxy) }
        }
    }

    private var tabMinHeight: CGFloat {
        RecordTabFold.tabMinHeight(
            visibleHeight: visibleHeight, pickerHeight: pickerHeight, spacing: Self.sectionSpacing,
            bottomPadding: Self.pageBottom
        )
    }

    /// Folds the top away. A block that changes place: with Reduce Motion it is simply there.
    private func showSections(_ proxy: ScrollViewProxy) {
        withAnimation(MotionChange.animation(.settle, policy: motionPolicy)) {
            proxy.scrollTo(Self.sectionsID, anchor: UnitPoint(x: 0.5, y: RecordTabFold.parkShare(
                gap: Self.pickerGap, visibleHeight: visibleHeight, pickerHeight: pickerHeight
            )))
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
                    clientID: clientID, repository: vault.repository, records: vault.repository,
                    fileStore: vault.repository, catalogStore: vault.repository, profile: profile,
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
            onMessage: { onAgendaSheet(.clientMessage(.init(clientID: clientID, kind: .general))) },
            onCall: viewModel.canCall ? { viewModel.call() } : nil,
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
