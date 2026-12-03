//
//  SavedStepView.swift
//  BelloHub
//

import SwiftUI

/// "Visit registered", after "Finalize" (the approved prototype): who and when, "Finalized" and until when it can still
/// be edited, the next steps as rows (`SavedNextSteps`) and the summary of what she wrote (`VisitRecap`), with "Open"
/// to the visit's details. "Done" only closes the screen. The 24-hour window is the chip; after it, changes are logged
/// corrections on the visit's details.
struct SavedStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onBook: (AgendaSheet) -> Void
    var onRecordSheet: (RecordSheet) -> Void = { _ in }
    let onDone: () -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @State private var reminded = false
    @State private var postRequest: PhotoPostRequest?
    /// "Always remember", for the visit just saved. Optional: it never stands between her and Done.
    @State private var remember: RememberAlwaysViewModel?
    @State private var showsAbout = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header
                if let remember, let client = viewModel.client {
                    RememberAlwaysCard(
                        viewModel: remember, firstName: client.firstName, onSee: { showsAbout = true }
                    )
                }
                VStack(alignment: .leading, spacing: Spacing.row) {
                    SectionHeader("visitForm.section.next", placement: .inline)
                    ListCard(dividerInset: Spacing.md) {
                        ForEach(steps, id: \.self) { step in row(step) }
                    }
                    // Level 3 next to the row that failed (D125); when it works, the toast says so and the row goes.
                    if viewModel.bookingCompletion == .failed {
                        ErrorNotice(
                            message: LocalizedStringResource("appointment.error.action").resolved(in: locale),
                            actionTitle: "treatmentFlow.retry", action: { viewModel.completeBooking() }
                        )
                        .accessibilityIdentifier("treatmentFlow.saved.completeBookingError")
                    }
                }
                recap
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.bg)
        .navigationBarBackButtonHidden()
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("treatmentFlow.saved")
        .belloFullScreenCover(item: $postRequest) { PhotoPostView(request: $0) }
        .belloSheet(isPresented: $showsAbout) { ClientRecordSheet(clientID: viewModel.clientID, section: .info) }
        .onAppear(perform: startRemembering)
        .onAppear { reminded = notifications?.hasCheckInReminder(clientID: viewModel.clientID) ?? false }
        .safeAreaInset(edge: .bottom) {
            FlowBottomBar {
                Button(action: onDone) { Text("treatmentFlow.saved.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("treatmentFlow.saved.doneButton")
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(spoken: meta, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            // The visit is saved: the one confirmation the clinical steps allow (docs/09-MOTION.md section 3.6), said
            // to VoiceOver as the screen opens; it never delays the rows below.
            Text("visitForm.saved.savedTitle").font(Typography.title).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .announcesScreen("visitForm.saved.savedTitle")
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                StatusChip(label: "record.status.finalized", style: StatusPalette.completed)
                if let until = editableUntil {
                    StatusChip(
                        text: Text(
                            spoken: LocalizedStringResource("visitForm.saved.editableUntil \(until)"), locale: locale
                        ),
                        style: StatusPalette.info
                    )
                        .accessibilityIdentifier("treatmentFlow.saved.lock")
                }
            }
        }
    }

    private func startRemembering() {
        guard remember == nil, viewModel.savedRecord?.isDraft == false else { return }
        remember = RememberAlwaysViewModel(
            recordID: viewModel.recordID, repository: viewModel.repository, formatters: viewModel.formatters,
            locale: locale, toasts: viewModel.toasts
        )
    }

    /// "Marina Costa · Today · 16:00".
    private var meta: String {
        let today = LocalizedStringResource("calendar.today").resolved(in: locale)
        let when = viewModel.formatters.dayAndTime(viewModel.visitDate, now: viewModel.now(), today: today,
                                                   tomorrow: today)
        return [viewModel.client.map { BidiIsolate.wrap($0.name) }, when].compactMap { $0 }.joined(separator: " · ")
    }

    /// The time tomorrow the record locks, on the iPhone's clock.
    private var editableUntil: String? {
        guard let record = viewModel.savedRecord, !record.isDraft else { return nil }
        return BidiIsolate.wrapLeftToRight(viewModel.phoneClock.time(record.lockedAt))
    }

    // MARK: - Next steps

    private var steps: [SavedNextSteps.Step] {
        SavedNextSteps.make(
            hasPair: post != nil, hasBooking: viewModel.visitAppointmentID != nil,
            offersMarkDone: viewModel.offersToCompleteBooking, withReaction: viewModel.savedWithReaction,
            canRemind: reminded || (notifications != nil && permissions?.status(of: .notifications) == .granted)
        )
    }

    /// The post of this visit's before and after, nil without a pair.
    private var post: PhotoPostRequest? {
        PhotoPostRequestRules.request(
            visitPhotos: viewModel.photos.map(\.photo),
            procedure: viewModel.savedRecord?.serviceName ?? viewModel.serviceName
        )
    }

    @ViewBuilder
    private func row(_ step: SavedNextSteps.Step) -> some View {
        switch step {
        case .createPost:
            SavedStepRow(
                icon: .photoStack, tint: .rose, title: Text("visitForm.next.createPost"),
                subtitle: Text("visitForm.next.createPost.detail"), identifier: "treatmentFlow.saved.createPost",
                action: { postRequest = post }, pictures: {
                    if let before = viewModel.pair.before, let after = viewModel.pair.after {
                        SavedPairThumbnails(before: before.data.thumbnail, after: after.data.thumbnail)
                    }
                }
            )
        case .sendAftercare:
            SavedStepRow(
                icon: .chat, tint: .sage, title: Text("visitForm.next.aftercare"),
                subtitle: Text("visitForm.next.aftercare.detail"), identifier: "treatmentFlow.saved.sendAftercare"
            ) {
                if let id = viewModel.visitAppointmentID { onBook(.message(appointmentID: id, suggested: .aftercare)) }
            }
        case .bookReturn:
            SavedStepRow(icon: .calendar, tint: .peach, title: Text("visitForm.saved.book"), subtitle: returnDetail,
                    identifier: "treatmentFlow.next.bookButton") {
                onBook(.newAppointment(
                    clientID: viewModel.clientID, startsAt: viewModel.suggestedDate(calendar: calendar),
                    prefill: viewModel.returnVisitPrefill
                ))
            }
        case .markDone:
            SavedStepRow(icon: .calendarCheck, tint: .sage, title: markDoneTitle, subtitle: nil,
                    identifier: "treatmentFlow.saved.completeBooking") {
                viewModel.completeBooking()
            }
            .buttonLoading(viewModel.bookingCompletion == .working)
        case .logReaction:
            SavedStepRow(icon: .alert, tint: .rose, title: Text("alerts.mailbox.checkin.logReaction"),
                    subtitle: Text("visitForm.next.reaction.detail"), identifier: "treatmentFlow.saved.logReaction") {
                onRecordSheet(viewModel.reactionSheet)
            }
        case .bookCheck:
            SavedStepRow(icon: .calendar, tint: .neutral, title: Text("incident.saved.bookCheck"), subtitle: nil,
                    identifier: "treatmentFlow.saved.bookCheck") {
                onBook(.newAppointment(clientID: viewModel.clientID, startsAt: nil,
                                       prefill: viewModel.reactionCheckPrefill))
            }
        case .remindTomorrow:
            SavedStepRow(icon: .bell, tint: .peach, title: remindTitle,
                    subtitle: reminded ? Text("treatmentFlow.saved.reaction.reminded") : nil,
                    identifier: reminded ? "treatmentFlow.saved.reminded" : "treatmentFlow.saved.remindTomorrow",
                    isDone: reminded) { remind() }
        }
    }

    /// "In 4 weeks · Dec 27".
    private var returnDetail: Text {
        let weeks = viewModel.formatters.weeksSpelled(viewModel.nextWeeks)
        let day = viewModel.formatters.recentDate(viewModel.suggestedDate(calendar: calendar), now: viewModel.now())
        let detail = LocalizedStringResource("visitForm.next.bookReturn.detail", defaultValue: "In \(weeks) · \(day)")
        return Text(spoken: detail, locale: locale)
    }

    /// "Mark the 16:00 appointment as completed" (the approved prototype, D135: "concluído" in pt-BR), one line that
    /// says which booking; "Mark as completed" when the booking is not loaded.
    private var markDoneTitle: Text {
        guard let booking = viewModel.appointment else { return Text("appointment.action.complete") }
        let time = BidiIsolate.wrapLeftToRight(viewModel.formatters.time(booking.startsAt))
        return Text(spoken: LocalizedStringResource(
            "visitForm.next.markDone.title", defaultValue: "Mark the \(time) appointment as completed"
        ), locale: locale)
    }

    /// "Remind me tomorrow to talk to Marina".
    private var remindTitle: Text {
        let name = BidiIsolate.wrap(viewModel.client?.firstName ?? "")
        return Text(spoken: LocalizedStringResource(
            "visitForm.next.remind", defaultValue: "Remind me tomorrow to talk to \(name)"
        ), locale: locale)
    }

    private func remind() {
        guard !reminded, let notifications else { return }
        reminded = true
        Task { await notifications.remindToCheckIn(clientID: viewModel.clientID) }
        // W49: the row says it in place; VoiceOver hears it.
        viewModel.toasts.announce(TreatmentToast.reminderTomorrow, haptic: true)
    }

    // MARK: - Summary

    private var recap: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                "visitForm.saved.summary",
                trailing: .action(Text("visitForm.saved.openVisit"), identifier: "treatmentFlow.saved.historyButton") {
                    viewModel.path.append(.record)
                },
                placement: .inline
            )
            let rows = recapRows
            if !rows.isEmpty {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(rows) { row in
                        LabeledValueRow(label: Text(verbatim: row.label)) { Text(verbatim: row.value) }
                            .accessibilityIdentifier("treatmentFlow.saved.summary.\(row.id)")
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("treatmentFlow.saved.summary")
            }
        }
    }

    private var recapRows: [VisitRecap.Row] {
        let locale = locale
        let yes = LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale)
        let no = LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale)
        let formatters = viewModel.formatters
        return VisitRecap.rows(
            draft: viewModel.draft, fields: viewModel.fields, photoCount: viewModel.photos.count,
            words: VisitRecap.Words(
                howItWent: LocalizedStringResource("treatmentFlow.result.title").resolved(in: locale),
                photos: LocalizedStringResource("visitForm.photos").resolved(in: locale),
                result: { $0.title.resolved(in: locale) },
                answer: { value, field in
                    TreatmentAnswerFormat.display(value, input: field.input, yes: yes, no: no, locale: locale)
                },
                count: { formatters.number($0) }
            )
        )
    }
}
