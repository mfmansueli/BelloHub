//
//  ClientProfileView.swift
//  BelloHub
//

import SwiftUI

/// 4.1 Client record: the center of following a client. The hero (name, contact, since when, chips and three small
/// actions); "Important to know" when there is anything; one "Para ver" line when something new arrived (D128); one
/// primary action that follows the day (`ClientRecordNextStep`, CLI-20: register today's visit, book the next one, or
/// message about the one ahead), with "Register visit" always beside it; then History (one timeline, open by default),
/// Photos, Information and Documents. Export, reactions, plans and editing sit in the actions menu.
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
    @State var viewingPhotos: PhotoViewerRequest?
    @State var postRequest: PhotoPostRequest?
    @State var about = ClientAboutSheets()
    private let vault: VaultService
    @Environment(ProfileService.self) var profile
    /// Check-ins and health forms that arrived and she has not looked at ("Para ver"); nil in previews.
    @Environment(MailboxService.self) private var mailbox: MailboxService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ToastService.self) var toasts: ToastService?
    @Environment(\.photoProcessing) private var photoProcessing
    /// Whether she has a booking link, for "Send your booking link"; nil in previews.
    @Environment(BookingSetupService.self) private var bookingSetup: BookingSetupService?
    /// Her form links and the answers not reviewed yet (FORMS-B/C); nil in previews.
    @Environment(FormLinkService.self) var formLinkService: FormLinkService?
    @Environment(FormResponseService.self) var formResponseService: FormResponseService?
    /// Her forms' versions, to read each answer against its own (FORMS-C); nil in previews.
    @Environment(FormsService.self) var formsService: FormsService?
    @Environment(\.locale) var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The bar takes the client's name once the hero that shows it has left the screen (14B, 14C).
    @State private var isHeroVisible = true
    /// The height a section needs so its switcher can reach the top of the screen, also with little in it (14N).
    @State private var sectionHeight: CGFloat = 0
    private static let sectionsID = "clientProfile.sections"
    /// How much of the hero still on screen counts as showing the name.
    private static let heroShare = 0.35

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
            .background(Palette.bg)
            .navigationTitle(Text(verbatim: isHeroVisible ? "" : viewModel.snapshot?.client.name ?? ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.snapshot != nil {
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
                PhotoCompareSheet(first: pair.first, second: pair.second, formatters: formatters,
                                  load: viewModel.fullPhoto(for:))
            }
            .belloFullScreenCover(item: $viewingPhotos) { request in PhotoViewerView(request: request) }
            .belloFullScreenCover(item: $postRequest) { request in PhotoPostView(request: request) }
            .modifier(ClientAboutPresenter(
                sheets: $about, viewModel: viewModel, vault: vault, toasts: toasts, formatters: formatters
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
            VStack(spacing: Spacing.md) {
                Skeleton(height: 180, cornerRadius: Radius.hero)
                Skeleton(height: 56, cornerRadius: Radius.button)
                Skeleton(height: 140, cornerRadius: Radius.card)
                Spacer(minLength: 0)
            }
            .padding(Spacing.gutter)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("clientProfile.loading"))
            .accessibilityIdentifier("clientProfile.loading")
        }
    }

    // MARK: - Overview

    private func overview(_ snapshot: ClientProfileSnapshot) -> some View {
        let now = Date()
        let client = snapshot.client
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    ClientProfileHero(
                        client: client, chips: viewModel.chips, canCall: viewModel.canCall,
                        canMessage: viewModel.canMessage, onCall: viewModel.call,
                        onMessage: { onAgendaSheet(.clientMessage(.init(clientID: client.id, kind: .general))) },
                        onEdit: { onOpen(.edit(clientID: client.id)) },
                        visits: snapshot.habits.visits, formatters: formatters, link: formLinks.first,
                        onOpenLink: formLinks.first.map { link in { openLink(link.id) } }
                    )
                    .onScrollVisibilityChange(threshold: Self.heroShare) { isHeroVisible = $0 }
                    beforeVisit(client, now: now)
                    if let line = ClientNews.line(news) {
                        ClientNewsLine(line: line, formatters: formatters, now: now) { openNews(line) }
                    }
                    nextStep(snapshot)
                    ClientRecordSectionPicker(selection: $viewModel.section).id(Self.sectionsID)
                    section(snapshot, now: now)
                        .frame(minHeight: viewModel.section == .history ? nil : sectionHeight, alignment: .top)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.sm)
                .padding(.bottom, Spacing.xl)
            }
            .refreshable { await viewModel.refreshAsync() }
            .accessibilityIdentifier("clientProfile.overview")
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.containerSize.height - geometry.contentInsets.top - geometry.contentInsets.bottom
            } action: { _, height in
                sectionHeight = max(0, height - Spacing.touchTarget - Spacing.md)
            }
            .onChange(of: viewModel.newFirstRequests) { showSections(proxy) }
            // A section she picks takes the screen: its switcher goes to the top (14B, 14C, 2B).
            .onChange(of: viewModel.section) { showSections(proxy) }
        }
    }

    private func showSections(_ proxy: ScrollViewProxy) {
        withAnimation(reduceMotion ? nil : Motion.ease(Motion.Duration.fade)) {
            proxy.scrollTo(Self.sectionsID, anchor: .top)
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
                changes: viewModel.changes, unlinkedPhotos: viewModel.timeline.unlinkedPhotos,
                filter: Binding(get: { viewModel.timelineFilter }, set: { viewModel.chooseFilter($0) }),
                newFirst: viewModel.showsNewFirst, formatters: formatters, now: now,
                actions: timelineActions(clientID: clientID), loadThumbnail: viewModel.thumbnail(for:)
            )
        case .photos:
            ClientPhotosSection(
                timeline: viewModel.timeline, sessions: viewModel.photoSessions, formatters: formatters, now: now,
                loadThumbnail: viewModel.thumbnail(for:), actions: photosActions
            )
        case .info:
            ClientInfoSection(
                snapshot: snapshot, formatters: formatters, now: now,
                onEditDetails: { onOpen(.edit(clientID: clientID)) },
                onBook: { onAgendaSheet(.newAppointment(clientID: clientID, startsAt: nil)) },
                fields: viewModel.fieldRows, fieldSources: viewModel.fieldSources,
                highlightedField: viewModel.highlightedField,
                aboutActions: aboutActions(clientID: clientID),
                onOpenPlan: { onOpen(.sessionPlan(clientID: clientID, planID: $0.id)) }
            )
        case .documents:
            ClientDocumentsSection(
                snapshot: snapshot, timeline: viewModel.timeline, formatters: formatters,
                health: ClientHealthViewModel(
                    clientID: clientID, repository: vault.repository, records: vault.repository, profile: profile,
                    photos: photoProcessing, locale: locale, toasts: toasts
                ),
                newFormIDs: newFormIDs, links: formLinks, answers: formAnswers,
                onOpenForm: { openHealthForm($0) }, onSendForm: sendForm,
                onExport: { onRecordSheet(.exportRecord(clientID: clientID)) }, onOpenLink: openLink,
                onOpenAnswer: openAnswer, onChange: viewModel.refresh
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

// MARK: - News and History (D128)

extension ClientProfileView {
    var news: [ClientNewsItem] {
        viewModel.news(messages: mailbox?.messages ?? [], imports: mailbox?.imports ?? [])
    }

    var newFormIDs: Set<UUID> {
        Set((mailbox?.imports ?? []).filter { $0.clientID == viewModel.clientID }.map(\.formID))
    }

    /// One new thing opens it; several open History with the new ones first.
    func openNews(_ line: ClientNews.Line) {
        switch line {
        case .one(let item): open(item.target)
        case .several: viewModel.showNewFirst()
        }
    }

    func open(_ target: ClientNewsItem.Target) {
        switch target {
        case .mailboxItem(let id): openMailboxItem(id)
        case .healthForm(_, let formID): openHealthForm(formID)
        case .formAnswer(let id): openAnswer(id)
        }
    }

    /// A check-in still in Alerts: its card there, where she keeps or deletes it.
    func openMailboxItem(_ id: String) {
        navigation?.open(NotificationDestination(tab: .alerts, screen: .alertsFocus(.mailboxItem(id: id))))
    }

    /// A health form's answers; opening one that just arrived is looking at it, so it leaves "Para ver".
    func openHealthForm(_ formID: UUID) {
        for item in (mailbox?.imports ?? []) where item.formID == formID { mailbox?.markImportSeen(id: item.id) }
        onOpen(.health(clientID: viewModel.clientID, formID: formID))
    }

    /// "Send form": the form picker (health form and her own forms, D132), from the ⋯ menu and Documents.
    func sendForm() {
        onRecordSheet(.sendForm(clientID: viewModel.clientID))
    }

    func timelineActions(clientID: UUID) -> RecordTimelineActions {
        RecordTimelineActions(
            openVisit: openVisit, openRecord: { onRecord(.visit(recordID: $0)) },
            fillPending: { onVisitFlow(viewModel.pendingRecordRequest(for: $0)) },
            openIncident: { onRecordSheet(.incidentDetail(clientID: clientID, incidentID: $0.id)) },
            openMailboxItem: openMailboxItem, openHealthForm: openHealthForm, openAnswer: openAnswer,
            openLink: openLink, organizePhotos: { onRecordSheet(.organizePhotos(clientID: clientID)) }
        )
    }
}

// MARK: - Next step

private extension ClientProfileView {
    private func step(_ snapshot: ClientProfileSnapshot) -> ClientRecordNextStep {
        ClientRecordNextStep.make(
            snapshot: snapshot, hasRecordedVisits: !viewModel.timeline.visits.isEmpty,
            hasBookingLink: bookingSetup?.setup.slug != nil
        )
    }

    /// The canvas's pair (D142c): the main action as text alone, "+ Register visit" under it, then, with nothing
    /// booked, the day her return is due.
    private func nextStep(_ snapshot: ClientProfileSnapshot) -> some View {
        let step = step(snapshot)
        return VStack(spacing: Spacing.sm) {
            actionButton(step.primary, isPrimary: true)
            ForEach(Array(step.secondary.enumerated()), id: \.offset) { _, action in
                actionButton(action, isPrimary: false)
            }
            if step.primary == .book, let date = viewModel.suggestedReturn {
                Text(LocalizedStringResource(
                    "clientRecord.next.suggestedReturn",
                    defaultValue: "Suggested return by \(formatters.shortDate(date))"
                ))
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("clientRecord.next.suggestedReturn")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.nextStep")
    }

    @ViewBuilder
    private func actionButton(_ action: ClientRecordNextStep.Action, isPrimary: Bool) -> some View {
        let button = Button { perform(action) } label: {
            switch action {
            case .registerVisit where isPrimary:
                Text("clientRecord.register")
            case .registerVisit:
                Label { Text("clientRecord.register") } icon: { Image(icon: .plus) }
            case .book:
                Text("clientRecord.next.book")
            case .messageAbout:
                Text("clientRecord.next.message")
            }
        }
        .accessibilityIdentifier(identifier(action))
        if isPrimary {
            button.buttonStyle(.belloPrimary)
        } else {
            button.buttonStyle(.belloSecondary)
        }
    }

    private func identifier(_ action: ClientRecordNextStep.Action) -> String {
        switch action {
        case .registerVisit: "clientRecord.registerButton"
        case .book: "clientRecord.next.bookButton"
        case .messageAbout: "clientRecord.next.messageButton"
        }
    }

    private func perform(_ action: ClientRecordNextStep.Action) {
        let clientID = viewModel.clientID
        switch action {
        case .registerVisit: onVisitFlow(viewModel.newVisitRequest)
        case .book: onAgendaSheet(.newAppointment(clientID: clientID, startsAt: nil))
        case .messageAbout(let appointmentID): onAgendaSheet(.message(appointmentID: appointmentID))
        }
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
