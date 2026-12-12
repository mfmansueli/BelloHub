//
//  VisitDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// Everything about one visit (D163, V1): the service, who and when, over its before and after; the round actions; what
/// was done on the line she filled in, read only, with the step that corrects it; its photos; incidents and documents
/// tied to it; and, folded away at the end, the record's change history. A draft ends in the button that goes on.
struct VisitDetailContentView: View {
    @State private var viewModel: VisitDetailViewModel
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordSheet: RecordSheet?
    @State private var isReusing = false
    /// The new visit chosen in the reuse sheet, opened once that sheet is gone (one presentation at a time).
    @State private var pendingReuse: TreatmentFlowRequest?
    @State private var isSettingDay = false
    @State private var comparing: ComparedPhotos?
    @State private var viewingPhotos: PhotoViewerRequest?
    @State private var postRequest: PhotoPostRequest?
    @State private var isRemembering = false
    @State private var agendaSheet: AgendaSheet?
    @State private var isTopVisible = true
    /// How far the cover's photos go up behind the bar.
    @State private var coverReach: CGFloat = 0
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    init(recordID: UUID, vault: VaultService, profile: ProfileService, toasts: ToastService) {
        _viewModel = State(initialValue: VisitDetailViewModel(
            recordID: recordID, vault: vault, profile: profile, toasts: toasts
        ))
    }

    var body: some View {
        content
            .background { page }
            .environment(\.isOnMist, pair == nil)
            .navigationTitle(isTopVisible ? Text(verbatim: "") : title)
            .navigationSubtitle(Text(verbatim: isTopVisible ? "" : viewModel.client?.name ?? ""))
            .navigationBarTitleDisplayMode(.inline)
            // The status bar is light over the photos, whose top is shaded in both appearances.
            .toolbarColorScheme(isTopVisible && pair != nil ? .dark : nil, for: .navigationBar)
            .toolbar {
                if viewModel.record != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        VisitDetailMenu(
                            viewModel: viewModel, formatters: formatters, onRemember: { isRemembering = true },
                            onReportIncident: reportIncident, onSetDay: { isSettingDay = true }
                        )
                    }
                }
            }
            .task { viewModel.startListening() }
            .onDisappear { viewModel.stopListening() }
            .belloSheet(item: $viewModel.draft) { _ in
                RecordCorrectionSheet(viewModel: viewModel).toastHost(inPresentation: true)
            }
            .belloSheet(isPresented: $isReusing, onDismiss: openPendingReuse) {
                if let record = viewModel.values?.applied {
                    ReuseVisitSheet(record: record) { parts in
                        pendingReuse = viewModel.reuseRequest(parts: parts)
                        isReusing = false
                    }
                }
            }
            .belloSheet(isPresented: $isSettingDay) {
                VisitDaySheet(viewModel: viewModel).toastHost(inPresentation: true)
            }
            .belloSheet(item: $comparing) { pair in
                PhotoCompareSheet(first: pair.first, second: pair.second, formatters: formatters,
                                  load: viewModel.fullPhoto(for:))
            }
            .belloFullScreenCover(item: $viewingPhotos, onDismiss: viewModel.load) { PhotoViewerView(request: $0) }
            .belloFullScreenCover(item: $postRequest) { PhotoPostView(request: $0) }
            .belloSheet(isPresented: $isRemembering) { rememberSheet }
            .agendaSheet(item: $agendaSheet)
            .recordSheet(item: $recordSheet)
            .treatmentFlow(item: $visitFlow)
    }

    /// "Visit · 2 Dec": which one, when several are open one after the other.
    private var title: Text {
        guard let date = viewModel.visitDate?.date else { return Text("visitDetail.title") }
        let day = formatters.recentDate(date, now: Date())
        let title = LocalizedStringResource("visitDetail.title.on", defaultValue: "Visit · \(day)")
        return Text(spoken: title, locale: locale)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let values = viewModel.values, let state = viewModel.state, let visitDate = viewModel.visitDate {
            overview(values: values, state: state, visitDate: visitDate)
        } else if viewModel.isMissing {
            EmptyState(icon: .document, title: "visitDetail.missing.title", message: "visitDetail.missing.message")
                .accessibilityIdentifier("visitDetail.missing")
                .centeredOnScreen()
        } else if let message = viewModel.errorMessage {
            EmptyState(
                icon: .alert, title: Text("visitDetail.error.title"), message: Text(message),
                actions: [
                    .primary(Text("clientProfile.error.retry"), id: "visitDetail.retryButton", action: viewModel.load)
                ]
            )
            .accessibilityIdentifier("visitDetail.error")
            .centeredOnScreen()
        } else {
            VStack(spacing: Spacing.md) {
                Skeleton(height: 110, cornerRadius: Radius.card)
                Skeleton(height: 120, cornerRadius: Radius.card)
                Skeleton(height: 220, cornerRadius: Radius.card)
                Spacer(minLength: 0)
            }
            .padding(Spacing.gutter)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("visitDetail.loading"))
            .accessibilityIdentifier("visitDetail.loading")
        }
    }

    private func overview(values: RecordCurrentValues, state: VisitRecordState, visitDate: RecordVisitDate)
        -> some View {
        let now = Date()
        return ScrollView {
            // Outside the stagger: a rising cover would show the page above its photos.
            top(values: values, state: state, visitDate: visitDate, now: now)
                .onScrollVisibilityChange(threshold: 0.3) { isTopVisible = $0 }
            StaggeredStack(spacing: Spacing.lg) {
                if let message = viewModel.actionErrorMessage {
                    ErrorNotice(message: message, actionTitle: "recordHistory.error.dismiss",
                                action: viewModel.dismissActionError)
                }
                if !viewModel.conflictDifferences.isEmpty {
                    VisitConflictCard(
                        differences: viewModel.conflictDifferences, canUseOther: viewModel.canUseOtherVersion,
                        onUseOther: viewModel.useOtherVersion, onKeepThis: viewModel.keepThisVersion
                    )
                }
                if !visitDate.isVisitDay { VisitSetDayRow { isSettingDay = true } }
                if state != .draft { actions }
                answers(values, state: state)
                if let session = viewModel.planSession { VisitPlanRow(session: session) }
                VisitPhotosCard(
                    photos: viewModel.photos, formatters: formatters, loadThumbnail: viewModel.thumbnail(for:),
                    onAdd: openFlow, onChangeKind: { viewModel.setPhotoKind($0, of: $1) }, onOpen: openPhoto
                )
                VisitLinksCard(incidents: viewModel.incidents, documents: viewModel.documents, formatters: formatters,
                               onReportIncident: reportIncident, onOpenIncident: openIncident)
                reuseAction(state: state)
                VisitChangeHistoryCard(
                    trail: viewModel.trail, formatters: formatters, professionalName: viewModel.professionalName
                )
                .environment(\.isOnMist, false)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewModel.loadAsync() }
        .accessibilityIdentifier("visitDetail.overview")
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            max(geometry.contentInsets.top, -geometry.contentOffset.y)
        } action: { _, reach in
            coverReach = reach
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if state == .draft { continueBar } }
    }

    // MARK: - Sections

    @ViewBuilder
    private var page: some View {
        if pair != nil {
            Palette.bg.ignoresSafeArea()
        } else {
            MistBackdrop(pair: viewModel.record.map { .pair(for: $0.clientID.uuidString) })
        }
    }

    /// The visit's before and after, its cover; nil without both.
    private var pair: BeforeAfterPair? { PhotoComparisonRules.pairs(viewModel.photos).first }

    @ViewBuilder
    private func top(values: RecordCurrentValues, state: VisitRecordState, visitDate: RecordVisitDate, now: Date)
        -> some View {
        let header = VisitDetailHeader(
            record: values.record, clientName: viewModel.client?.name ?? "", visitDate: visitDate, state: state,
            correctedDaysAgo: VisitCorrectionMarks.daysSinceLatest(
                in: viewModel.corrections, now: now, calendar: formatters.calendar
            ),
            formatters: formatters, now: now, onPhoto: pair != nil
        )
        if let pair {
            PhotoCover(topInset: coverReach) {
                VisitCoverPhotos(
                    pair: pair, loadThumbnail: viewModel.thumbnail(for:), loadFull: viewModel.fullPhoto(for:)
                )
            } words: {
                header
            }
        } else {
            header.padding(.top, Spacing.sm)
        }
    }

    private var actions: some View {
        VisitDetailActions(
            onCompare: pair.map { pair in { comparing = ComparedPhotos(first: pair.before, second: pair.after) } },
            onPost: viewModel.postRequest.map { request in { postRequest = request } },
            onCare: sendCare, onReturn: bookReturn
        )
    }

    /// What was done, how it went and what comes next, and the step that corrects it.
    private func answers(_ values: RecordCurrentValues, state: VisitRecordState) -> some View {
        let rows = VisitDetailRows(values, entries: viewModel.entries, formatters: formatters)
        return VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(
                "visitDetail.group.done",
                trailing: state == .draft ? .none : .action(
                    Text("visitDetail.correct"), identifier: "visitDetail.completeButton", perform: complete
                ),
                placement: .inline
            )
            if rows.isEmpty {
                Text("visitDetail.fields.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            VisitAnswersLine(
                rows: rows, empty: state == .draft ? viewModel.emptyFields : [], corrections: viewModel.corrections,
                formatters: formatters, now: viewModel.now()
            )
        }
    }

    /// Continuing is the next step of a draft.
    private var continueBar: some View {
        FloatingDock {
            Button(action: openFlow) { Text("visitDetail.draft.continue") }
                .buttonStyle(.belloPrimary)
                .accessibilityHint(Text("visitDetail.draft.message"))
                .accessibilityIdentifier("visitDetail.continueButton")
        }
    }

    private func reuseAction(state: VisitRecordState) -> some View {
        VStack(spacing: Spacing.sm) {
            Button { isReusing = true } label: {
                Label { Text("visitDetail.reuse") } icon: { Image(icon: .copy) }
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("visitDetail.reuseButton")
            if state == .locked {
                Text("visitDetail.lockedNote")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// What she keeps here shows before every visit; this visit, locked or not, is never touched.
    private var rememberSheet: some View {
        RememberAlwaysSheet(
            viewModel: RememberAlwaysViewModel(
                recordID: viewModel.recordID, repository: viewModel.vault.repository, formatters: formatters,
                locale: locale, toasts: viewModel.toasts
            ),
            firstName: viewModel.client?.firstName ?? "", onClose: viewModel.remembered
        )
        .toastHost(inPresentation: true)
    }
}

// MARK: - Actions

extension VisitDetailContentView {
    /// Continues a draft, or opens the visit flow to add photos or complete a record still open.
    private func openFlow() {
        visitFlow = viewModel.continueRequest
    }

    private func openPhoto(_ photo: Photo) {
        guard let clientID = viewModel.record?.clientID else { return }
        viewingPhotos = PhotoViewerRequest(clientID: clientID, photos: viewModel.photos, start: photo)
    }

    private func openPendingReuse() {
        guard let request = pendingReuse else { return }
        pendingReuse = nil
        visitFlow = request
    }

    /// A draft or an open record is completed in the flow; a locked one only by a logged correction.
    private func complete() {
        if viewModel.state == .locked {
            viewModel.beginCorrection()
        } else {
            openFlow()
        }
    }

    /// The aftercare of its booking; a visit with none opens a message to her.
    private func sendCare() {
        guard let record = viewModel.record else { return }
        agendaSheet = record.appointmentID.map { .message(appointmentID: $0, suggested: .aftercare) }
            ?? .clientMessage(ClientMessageRequest(clientID: record.clientID, kind: .general))
    }

    private func bookReturn() {
        guard let record = viewModel.record else { return }
        agendaSheet = .newAppointment(
            clientID: record.clientID, startsAt: nil, prefill: NewAppointmentPrefill(serviceID: record.serviceID)
        )
    }

    private func reportIncident() {
        guard let record = viewModel.record else { return }
        recordSheet = .incident(clientID: record.clientID, appointmentID: record.appointmentID, recordID: record.id)
    }

    private func openIncident(_ incident: Incident) {
        recordSheet = .incidentDetail(clientID: incident.clientID, incidentID: incident.id)
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}
