//
//  AppointmentReadyLine.swift
//  BelloHub
//

import SwiftUI

/// Getting ready for a visit, on one line of dots, while it still holds its time (D127, D166): the reminder, her photo
/// reminder for the service, the pre-visit checks with their own steps (`PreVisitLines`) and the signed consent, which
/// opens the client's Documents (D173). Amber words, sign and dot ask for her; a gray dot only says. With nothing to
/// say it is not there (9E, 9F). It informs and never blocks (D16). Her allergies, sensitivities and important note are
/// above it, in the summary.
struct AppointmentReadyLine: View {
    let reminder: AppointmentReminder
    /// Nil until the checks are read.
    let checklist: PreVisitChecklist?
    let serviceName: String
    let showsPhotoReminder: Bool
    let formatters: Formatters
    let now: Date
    let actions: Actions
    /// False while the summary above already offers to send the form (9E).
    var showsHealthForm = true
    /// The client, for the consents' Sign here and Send (P8, F13); nil in previews.
    var client: Client?
    var onSigned: () -> Void = {}
    @Environment(\.locale) private var locale

    /// What its rows do.
    struct Actions {
        var onConfirmed: () -> Void = {}
        var onMarkSent: () -> Void = {}
        var onRemind: () -> Void = {}
        /// D176: Call, when the reminder was not sent in time.
        var onCall: () -> Void = {}
        var onRecord: (ClientHealthStart) -> Void = { _ in }
        /// Nil when it is not time to ask for the health form.
        var onSendHealthForm: (() -> Void)?
        var onOpenHealth: () -> Void = {}
    }

    private enum Row {
        case reminder
        case photos
        case check(PreVisitLine)
        case consent(Date)
        /// D188: a consent waits for the client's signature.
        case consentWaiting
    }

    private var rows: [Row] {
        var rows: [Row] = []
        if reminder != .notSent { rows.append(.reminder) }
        if showsPhotoReminder { rows.append(.photos) }
        if let checklist {
            let lines = PreVisitLines(
                checklist: checklist, serviceName: serviceName, formatters: formatters, now: now, locale: locale,
                canSendHealthForm: actions.onSendHealthForm != nil, showsHealthForm: showsHealthForm
            )
            rows += lines.all.map(Row.check)
            switch checklist.consentStatus {
            case .signed(let signed):
                if AppointmentDetailRules.showsSignedConsent(checklist) { rows.append(.consent(signed)) }
            case .waiting: rows.append(.consentWaiting)
            case .none: break
            }
        }
        return rows
    }

    /// The consents worth her attention (F13), under the same title; the health form is a line above.
    private var care: BeforeVisitCare? {
        guard let care = checklist?.care, client != nil, !care.actionable.isEmpty else { return nil }
        return care
    }

    var body: some View {
        let rows = rows
        if !rows.isEmpty || care != nil {
            VStack(alignment: .leading, spacing: Spacing.md) {
                SectionHeader("appointment.beforeYouStart", placement: .inline)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                        TimelineRow(dot: dot(row), isLast: index == rows.count - 1) { content(row) }
                    }
                }
                if let care, let client {
                    BeforeVisitCareCard(
                        care: care, client: client, formatters: formatters, identifierPrefix: "appointment",
                        showsHealth: false, onSigned: onSigned
                    )
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("appointment.beforeYouStart")
        }
    }

    // MARK: - Rows

    private func dot(_ row: Row) -> TimelineDot {
        switch row {
        case .reminder: .area(.messages)
        case .photos, .consent: .area(.clients)
        case .consentWaiting: .needed
        case .check(let line): line.tone == .warning ? .needed : .quiet
        }
    }

    @ViewBuilder
    private func content(_ row: Row) -> some View {
        switch row {
        case .reminder:
            AppointmentReminderRow(
                reminder: reminder, formatters: formatters, onConfirmed: actions.onConfirmed,
                onMarkSent: actions.onMarkSent, onRemind: actions.onRemind, onCall: actions.onCall
            )
        case .photos:
            words(Text(spoken: LocalizedStringResource(
                "appointment.photoReminder",
                defaultValue: "Take the before and after photos. You set this reminder for \(serviceName)."
            ), locale: locale))
            .accessibilityIdentifier("appointment.photoReminder")
        case .check(let line): check(line)
        case .consent(let signed): consent(signed)
        case .consentWaiting: consentWaiting
        }
    }

    private func words(_ text: Text, color: Color = Palette.ink) -> some View {
        text
            .font(Typography.meta)
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func check(_ line: PreVisitLine) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            checkWords(line)
                .accessibilityIdentifier("preVisit.line.\(line.id)")
            switch line.step {
            case .record(let start):
                link("health.patch.record", identifier: "preVisit.action.\(start.rawValue)") { actions.onRecord(start) }
            case .sendHealthForm:
                if let send = actions.onSendHealthForm {
                    link("appointment.sendHealthForm", identifier: "appointment.sendHealthFormButton", action: send)
                }
            case nil: EmptyView()
            }
        }
    }

    /// A warning keeps its amber words and its sign: it must not read like the lines that only say.
    @ViewBuilder
    private func checkWords(_ line: PreVisitLine) -> some View {
        if line.tone == .warning {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                Image(icon: .alert)
                    .iconFont(14, weight: .semibold)
                    .accessibilityHidden(true)
                words(line.text, color: Palette.amberDeepText)
            }
            .foregroundStyle(Palette.amberDeepText)
            .accessibilityElement(children: .combine)
        } else {
            words(line.text)
        }
    }

    private func link(
        _ title: LocalizedStringKey, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) { Text(title) }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier(identifier)
    }

    /// The consent the client has not signed yet: it opens her Documents, where it waits.
    private var consentWaiting: some View {
        Button(action: actions.onOpenHealth) {
            ListRowContent(title: Text("consent.title.edit"), accessories: [.chevron]) {
                Text("preVisit.consent.waiting")
            }
            .frame(minHeight: Spacing.touchTarget, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("preVisit.line.consentWaiting")
    }

    private func consent(_ signed: Date) -> some View {
        Button(action: actions.onOpenHealth) {
            ListRowContent(title: Text("consent.title.edit"), accessories: [.chevron]) {
                Text(spoken: LocalizedStringResource(
                    "health.consent.signedOn", defaultValue: "Signed · \(formatters.recentDate(signed, now: now))"
                ), locale: locale)
            }
            .frame(minHeight: Spacing.touchTarget, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("preVisit.line.consent")
    }
}

#if DEBUG
#Preview {
    AppointmentReadyLine(
        reminder: .waiting(.conversationOpened(at: Date())), checklist: nil, serviceName: "Deep cleansing",
        showsPhotoReminder: true, formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "USD"),
        now: Date(), actions: AppointmentReadyLine.Actions()
    )
    .padding()
    .background(MistBackdrop())
}
#endif
