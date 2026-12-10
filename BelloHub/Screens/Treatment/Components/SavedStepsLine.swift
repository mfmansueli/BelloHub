//
//  SavedStepsLine.swift
//  BelloHub
//

import SwiftUI

/// "What now" on the Saved step (D163, S1): the steps on a line, the next one in orange, each opening where it is done.
struct SavedStepsLine: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onBook: (AgendaSheet) -> Void
    let onRecordSheet: (RecordSheet) -> Void
    let onPost: (PhotoPostRequest) -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @Environment(SendQueueService.self) private var queue: SendQueueService?
    /// "When should the request show in To send?" (F14).
    @State private var asksPhotoDay = false

    private var steps: [SavedNextSteps.Step] {
        viewModel.savedSteps(
            canRemind: notifications != nil && permissions?.status(of: .notifications) == .granted
        )
    }

    private var progress: SavedProgress { viewModel.savedProgress }

    var body: some View {
        let steps = steps
        let current = SavedNextSteps.current(steps, done: progress.done)
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader("visitForm.saved.now", placement: .inline)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(steps, id: \.self) { step in
                    row(step, isCurrent: step == current, isLast: step == steps.last)
                }
            }
        }
        .onAppear {
            if notifications?.hasCheckInReminder(clientID: viewModel.clientID) == true {
                viewModel.savedProgress.setReminder = true
            }
            if let queue { viewModel.readPhotoPlan(in: queue) }
        }
    }

    // MARK: - Rows

    @ViewBuilder
    private func row(_ step: SavedNextSteps.Step, isCurrent: Bool, isLast: Bool) -> some View {
        let state = state(step, isCurrent: isCurrent)
        switch step {
        case .bookReturn:
            SavedStepRow(title: returnTitle, subtitle: returnDetail, state: state, isLast: isLast,
                         identifier: "treatmentFlow.next.bookButton", action: book)
        case .sendAftercare:
            SavedStepRow(title: word("visitForm.next.aftercare"), subtitle: word("visitForm.next.aftercare.detail"),
                         state: state, isLast: isLast, identifier: "treatmentFlow.saved.sendAftercare",
                         action: sendCare)
        case .followUpPhotos:
            SavedStepRow(title: word("visitForm.next.followUpPhotos"), subtitle: photosDetail, state: state,
                         isLast: isLast, identifier: "treatmentFlow.saved.followUpPhotos") { asksPhotoDay = true }
                .anchoredConfirmation(Text("visitForm.next.followUpPhotos.when"), isPresented: $asksPhotoDay) {
                    ForEach(FollowUpPhotoRules.dayOptions, id: \.self) { days in
                        Button { planPhotos(days) } label: {
                            Text(verbatim: dayText(viewModel.photosDueDay(days: days)))
                        }
                        .accessibilityIdentifier("treatmentFlow.saved.followUpPhotos.\(days)")
                    }
                }
        case .logReaction:
            SavedStepRow(title: word("alerts.mailbox.checkin.logReaction"),
                         subtitle: word("visitForm.next.reaction.detail"), state: state, isLast: isLast,
                         canRepeat: false, identifier: "treatmentFlow.saved.logReaction") {
                onRecordSheet(viewModel.reactionSheet)
            }
        case .remindTomorrow:
            SavedStepRow(title: remindTitle,
                         subtitle: progress.setReminder ? word("treatmentFlow.saved.reaction.reminded") : nil,
                         state: state, isLast: isLast, canRepeat: false,
                         identifier: progress.setReminder ? "treatmentFlow.saved.reminded"
                             : "treatmentFlow.saved.remindTomorrow", action: remind)
        case .createPost:
            SavedStepRow(title: word("visitForm.next.createPost"), subtitle: word("visitForm.next.createPost.detail"),
                         state: state, isLast: isLast, identifier: "treatmentFlow.saved.createPost") {
                if let post = viewModel.postRequest { onPost(post) }
            }
        }
    }

    private func state(_ step: SavedNextSteps.Step, isCurrent: Bool) -> SavedStepRow.State {
        if progress.done.contains(step) { return .done(word(doneKey(step))) }
        guard isCurrent else { return .waiting }
        return .current(action: step == .bookReturn ? word("followUpQueue.action.book") : nil)
    }

    private func doneKey(_ step: SavedNextSteps.Step) -> String.LocalizationValue {
        switch step {
        case .bookReturn: "appointment.status.booked"
        // The app opens the chat; it cannot know she sent it (D14).
        case .sendAftercare: "visitForm.next.aftercare.opened"
        case .createPost: "visitForm.next.createPost.saved"
        case .followUpPhotos: "visitForm.next.followUpPhotos.planned"
        case .logReaction, .remindTomorrow: "visitForm.next.done"
        }
    }

    // MARK: - Words

    private var returnTitle: String {
        word(progress.nextAppointment == nil ? "visitForm.saved.book" : "visitForm.saved.returnBooked")
    }

    /// "In 4 weeks · Dec 27", or the day and time of the appointment she has.
    private var returnDetail: String {
        let formatters = viewModel.formatters
        if let next = progress.nextAppointment {
            return formatters.dayAndTime(
                next.startsAt, now: viewModel.now(), today: word("calendar.today"),
                tomorrow: word("clientProfile.tomorrow")
            )
        }
        let weeks = formatters.weeksSpelled(viewModel.nextWeeks)
        let day = formatters.recentDate(viewModel.suggestedDate(calendar: calendar), now: viewModel.now())
        return LocalizedStringResource("visitForm.next.bookReturn.detail", defaultValue: "In \(weeks) · \(day)")
            .resolved(in: locale)
    }

    /// "Skin check · the client sends them by link", or the day it goes to "To send" once planned.
    private var photosDetail: String {
        let title = BidiIsolate.wrap(viewModel.photoForm?.title ?? "")
        if let due = progress.photosDue {
            let day = dayText(due)
            return LocalizedStringResource(
                "visitForm.next.followUpPhotos.due", defaultValue: "\(title) · in To send on \(day)"
            ).resolved(in: locale)
        }
        return LocalizedStringResource(
            "visitForm.next.followUpPhotos.detail", defaultValue: "\(title) · the client sends them by link"
        ).resolved(in: locale)
    }

    private func dayText(_ day: Date) -> String {
        viewModel.formatters.recentDate(day, now: viewModel.now())
    }

    /// "Remind me tomorrow to talk to Marina".
    private var remindTitle: String {
        let name = BidiIsolate.wrap(viewModel.client?.firstName ?? "")
        return LocalizedStringResource("visitForm.next.remind", defaultValue: "Remind me tomorrow to talk to \(name)")
            .resolved(in: locale)
    }

    private func word(_ key: String.LocalizationValue) -> String {
        LocalizedStringResource(key).resolved(in: locale)
    }

    // MARK: - Actions

    private func book() {
        onBook(.newAppointment(
            clientID: viewModel.clientID, startsAt: viewModel.suggestedDate(calendar: calendar),
            prefill: viewModel.returnVisitPrefill
        ))
    }

    private func sendCare() {
        if let id = viewModel.visitAppointmentID { onBook(.message(appointmentID: id, suggested: .aftercare)) }
    }

    private func planPhotos(_ days: Int) {
        guard let queue else { return }
        viewModel.planFollowUpPhotos(days: days, in: queue)
        viewModel.toasts.announce(TreatmentToast.photosPlanned, haptic: true)
    }

    private func remind() {
        guard !progress.setReminder, let notifications else { return }
        viewModel.savedProgress.setReminder = true
        Task { await notifications.remindToCheckIn(clientID: viewModel.clientID) }
        // W49: the row says it in place; VoiceOver hears it.
        viewModel.toasts.announce(TreatmentToast.reminderTomorrow, haptic: true)
    }
}
