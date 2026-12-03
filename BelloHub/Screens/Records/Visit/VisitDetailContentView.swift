//
//  VisitDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// Everything about one visit: the day, the service and the record's state; its photos; every field she filled
/// (technique, products, her own fields, result and reaction, aftercare and what comes next); incidents and documents
/// tied to it; and, folded away at the end, the record's change history. From here she adds a photo, completes or
/// corrects the record, or uses it as the base of a new visit.
struct VisitDetailContentView: View {
    @State private var viewModel: VisitDetailViewModel
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordSheet: RecordSheet?
    @State private var isReusing = false
    /// The new visit chosen in the reuse sheet, opened once that sheet is gone (one presentation at a time).
    @State private var pendingReuse: TreatmentFlowRequest?
    @State private var isSettingDay = false
    @State private var isLinkingBooking = false
    @State private var comparing: ComparedPhotos?
    @State private var viewingPhotos: PhotoViewerRequest?
    @State private var postRequest: PhotoPostRequest?
    @State private var showsHistory = false
    @State private var isRemembering = false
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    init(recordID: UUID, vault: VaultService, profile: ProfileService, toasts: ToastService) {
        _viewModel = State(initialValue: VisitDetailViewModel(
            recordID: recordID, vault: vault, profile: profile, toasts: toasts
        ))
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(title)
            .navigationSubtitle(Text(verbatim: viewModel.client?.name ?? ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.record != nil {
                    ToolbarItem(placement: .topBarTrailing) { menu }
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
            .recordSheet(item: $recordSheet)
            .treatmentFlow(item: $visitFlow)
    }

    /// "Visit · 2 Dec": which one, when several are open one after the other.
    private var title: Text {
        guard let date = viewModel.visitDate?.date else { return Text("visitDetail.title") }
        let day = formatters.recentDate(date, now: Date())
        return Text(LocalizedStringResource("visitDetail.title.on", defaultValue: "Visit · \(day)").localized(in: locale))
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
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VisitDetailHeader(record: values.record, visitDate: visitDate, state: state, formatters: formatters,
                                  now: now, onSetDay: { isSettingDay = true })
                if let message = viewModel.actionErrorMessage {
                    ErrorNotice(message: message, actionTitle: "recordHistory.error.dismiss",
                                action: viewModel.dismissActionError)
                }
                if state == .draft { draftNotice }
                if let session = viewModel.planSession { VisitPlanRow(session: session) }
                VisitPhotosCard(
                    photos: viewModel.photos, formatters: formatters, loadThumbnail: viewModel.thumbnail(for:),
                    onAdd: openFlow, onCompare: { comparing = ComparedPhotos(first: $0, second: $1) },
                    onCreatePost: viewModel.postRequest.map { request in { postRequest = request } },
                    onChangeKind: { viewModel.setPhotoKind($0, of: $1) }, onOpen: openPhoto
                )
                VisitFieldsCard(
                    values: values, entries: viewModel.entries, corrections: viewModel.corrections,
                    now: viewModel.now()
                )
                VisitLinksCard(incidents: viewModel.incidents, documents: viewModel.documents, formatters: formatters,
                               onReportIncident: reportIncident, onOpenIncident: openIncident)
                actions(state: state)
                changeHistory
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewModel.loadAsync() }
        .accessibilityIdentifier("visitDetail.overview")
    }

    // MARK: - Sections

    /// Level 2 (D125): continuing the draft is an action, not urgent; the header's chip already says draft.
    private var draftNotice: some View {
        ActionLine(
            text: Text("visitDetail.draft.title"), actionTitle: Text("visitDetail.draft.continue"),
            identifier: "visitDetail.continueButton", hint: Text("visitDetail.draft.message"), action: openFlow
        )
    }

    private func actions(state: VisitRecordState) -> some View {
        VStack(spacing: Spacing.sm) {
            if state != .draft {
                Button(action: complete) {
                    Label { Text("visitDetail.complete") } icon: { Image(icon: .pencil) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("visitDetail.completeButton")
            }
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

    /// The record's own story (created, finalized, locked, every correction), folded away: it is about the record,
    /// not about the client.
    private var changeHistory: some View {
        DisclosureGroup(isExpanded: $showsHistory) {
            VStack(alignment: .leading, spacing: 0) {
                let trail = viewModel.trail
                ForEach(Array(trail.enumerated()), id: \.element.id) { index, entry in
                    RecordTrailRow(entry: entry, formatters: formatters, professionalName: viewModel.professionalName,
                                   isLast: index == trail.count - 1)
                }
            }
            .padding(.top, Spacing.md)
        } label: {
            Label { Text("visitDetail.history") } icon: { Image(icon: .history) }
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
        }
        .tint(Palette.ink2)
        .padding(Spacing.md)
        .belloCard()
        // A container, so the identifier names the card and leaves each trail row its own ("recordHistory.trail.…").
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.history")
    }

    private var menu: some View {
        Menu {
            if viewModel.state != .draft {
                Button { isRemembering = true } label: {
                    Label { Text("rememberAlways.sheet.title") } icon: { Image(icon: .user) }
                }
                .accessibilityIdentifier("visitDetail.menu.remember")
                Divider()
            }
            Button { isSettingDay = true } label: {
                Label { Text("visitDetail.setDay") } icon: { Image(icon: .calendar) }
            }
            Button(action: reportIncident) {
                Label { Text("clientProfile.record.incident") } icon: { Image(icon: .alert) }
            }
            if !viewModel.bookingCandidates.isEmpty {
                Button { isLinkingBooking = true } label: {
                    Label { Text("visitDetail.linkBooking") } icon: { Image(icon: .calendar) }
                }
                .accessibilityIdentifier("visitDetail.menu.linkBooking")
            }
            if viewModel.state == .locked {
                Button { viewModel.beginCorrection() } label: {
                    Label { Text("recordHistory.addCorrection") } icon: { Image(icon: .plus) }
                }
            }
        } label: {
            Image(icon: .ellipsis)
        }
        .accessibilityLabel(Text("clientRecord.menu.label"))
        // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
        .accessibilityInputLabels([Text("clientRecord.menu.label"), Text("voiceControl.more")])
        .accessibilityIdentifier("visitDetail.menu")
        // On the menu, not its item: the item is gone once the menu closes, so the question opens from the button
        // she opened the menu with.
        .anchoredConfirmation(Text("visitDetail.linkBooking.title"), isPresented: $isLinkingBooking) {
            ForEach(viewModel.bookingCandidates) { booking in
                Button(bookingLabel(booking)) { Task { await viewModel.linkBooking(booking) } }
                    .accessibilityIdentifier("visitDetail.linkBooking.\(booking.id.uuidString)")
            }
            Button(role: .cancel) {} label: { Text("common.cancel") }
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

    // MARK: - Actions

    /// "15:00 · Glow facial", in the business time zone.
    private func bookingLabel(_ booking: Appointment) -> String {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        let formatters = Formatters(
            locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD"
        )
        let time = BidiIsolate.wrapLeftToRight(formatters.time(booking.startsAt))
        return "\(time) · \(BidiIsolate.wrap(booking.serviceName))"
    }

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
