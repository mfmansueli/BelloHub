//
//  AppointmentBeforeYouStart.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" on the appointment (F13, CV-AN1-AN3): the one `BeforeVisitCareCard`, right under the visit.
/// What to read about the client always; while the visit holds its time, also what may be missing with its steps, the
/// checks, and the appointment's own rows at its end: the reminder, her photo reminder for the service and a consent
/// link still waiting for the client. A closed visit keeps only what to read.
struct AppointmentBeforeYouStart: View {
    let visit: VisitContext
    let summary: BeforeVisitSummary
    /// Nil until the checks are read.
    let checklist: PreVisitChecklist?
    let reminder: AppointmentReminder
    let showsPhotoReminder: Bool
    let formatters: Formatters
    let now: Date
    let actions: Actions
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    /// What its parts and rows do.
    struct Actions {
        var onOpenAbout: () -> Void = {}
        var onOpenLast: (BeforeVisitSummary.LastTime) -> Void = { _ in }
        var onRecordCheck: (ClientHealthStart) -> Void = { _ in }
        var onOpenDocuments: () -> Void = {}
        var onSigned: () -> Void = {}
        var onConfirmed: () -> Void = {}
        var onMarkSent: () -> Void = {}
        var onRemind: () -> Void = {}
        /// D176: Call, when the reminder was not sent in time.
        var onCall: () -> Void = {}
    }

    private var isAhead: Bool { AppointmentDetailRules.showsBeforeYouStart(visit.appointment) }

    private var showsReminder: Bool { isAhead && reminder != .notSent }

    private var isConsentWaiting: Bool {
        guard isAhead, case .waiting = checklist?.consentStatus else { return false }
        return true
    }

    /// The paperwork only while the visit is ahead and its checks are read.
    private var care: BeforeVisitCare {
        guard isAhead, let care = checklist?.care else { return BeforeVisitCare(health: .missing, consents: []) }
        return care
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader("beforeVisit.care.title", placement: .inline)
            BeforeVisitCareCard(
                care: care, client: visit.client, formatters: formatters, identifierPrefix: "appointment",
                showsHealth: isAhead && checklist != nil, onSigned: actions.onSigned,
                about: BeforeVisitAbout(
                    summary: summary, note: visit.appointment.privateNote,
                    noteByClient: visit.appointment.isNoteByClient, now: now,
                    onOpenAbout: actions.onOpenAbout, onOpenLast: actions.onOpenLast
                ),
                checks: isAhead ? checklist.map(BeforeVisitChecks.make) ?? [] : [],
                serviceName: visit.appointment.serviceName, onRecordCheck: actions.onRecordCheck,
                showsUpToDate: isAhead && checklist != nil,
                hasExtra: showsReminder || showsPhotoReminder || isConsentWaiting
            ) {
                if showsReminder { reminderRow }
                if showsPhotoReminder { photoRow }
                if isConsentWaiting { consentWaitingRow }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.beforeYouStart")
    }

    // MARK: - Rows

    private var reminderRow: some View {
        rowLayout(icon: .chat) {
            AppointmentReminderRow(
                reminder: reminder, formatters: formatters, onConfirmed: actions.onConfirmed,
                onMarkSent: actions.onMarkSent, onRemind: actions.onRemind, onCall: actions.onCall
            )
        }
    }

    private var photoRow: some View {
        let service = visit.appointment.serviceName
        return rowLayout(icon: .camera) {
            Text(spoken: LocalizedStringResource(
                "appointment.photoReminder",
                defaultValue: "Take the before and after photos. You set this reminder for \(service)."
            ), locale: locale)
            .font(Typography.meta)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("appointment.photoReminder")
    }

    /// A consent link the client has not signed yet: it opens her Documents, where it waits (D188).
    private var consentWaitingRow: some View {
        Button(action: actions.onOpenDocuments) {
            ListRowContent(title: Text("consent.title.edit"), accessories: [.chevron]) {
                IconTile(icon: .signature, area: .forms)
            } details: {
                Text("preVisit.consent.waiting")
            }
            .padding(Spacing.md)
            .frame(minHeight: Spacing.touchTarget, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("preVisit.line.consentWaiting")
    }

    /// At the accessibility sizes the icon goes over the words, as on Home's summary: beside them it takes the width a
    /// long word needs ("Anamnesebogen").
    private var iconLineLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
    }

    private func rowLayout(icon: Icon, @ViewBuilder content: () -> some View) -> some View {
        iconLineLayout {
            Image(icon: icon)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .iconFrame(width: IconTile.side)
                .accessibilityHidden(true)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
    }
}
