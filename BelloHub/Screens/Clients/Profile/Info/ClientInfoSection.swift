//
//  ClientInfoSection.swift
//  BelloHub
//

import SwiftUI

/// "Information" (D128): what she remembers about the client first ("O que lembrar": the note, the lists and her own
/// client fields), then contact and personal details, the next booking, the treatment plans and her private habits.
struct ClientInfoSection: View {
    let snapshot: ClientProfileSnapshot
    let formatters: Formatters
    let now: Date
    let onEditKnowledge: () -> Void
    let onEditDetails: () -> Void
    let onBook: () -> Void
    var fields: [ClientFieldRows.Row] = []
    var onFillField: (ClientFieldRows.Row) -> Void = { _ in }
    /// MORE-1's field editor ("New field"); nil hides the link until it lands.
    var onNewField: (() -> Void)?
    var onOpenPlan: (SessionPlan) -> Void = { _ in }
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "clientRecord.remember.title", actionTitle: "clientProfile.knowledge.edit",
                          action: onEditKnowledge, actionIdentifier: "clientProfile.knowledgeEditButton")
            KnowledgeSummaryCard(client: snapshot.client, fields: fields, formatters: formatters,
                                 onEdit: onEditKnowledge, onFill: onFillField)
            rememberFooter
            SectionHeader(title: "clientRecord.info.details", actionTitle: "clientProfile.edit",
                          action: onEditDetails, actionIdentifier: "clientRecord.info.editDetails")
            details
            SectionHeader(title: "clientProfile.next", actionTitle: "clientRecord.info.book", action: onBook,
                          actionIdentifier: "clientRecord.info.book")
            nextBooking
            if !snapshot.plans.isEmpty {
                SectionHeader("clientRecord.info.plans")
                ClientPlansSection(snapshot: snapshot, formatters: formatters, onOpen: onOpenPlan)
            }
            SectionHeader("clientProfile.habits.title",
                          trailing: .note(Text("clientProfile.habits.private"), icon: .lock))
            HabitsCard(habits: snapshot.habits, source: snapshot.client.source, clientID: snapshot.client.id)
        }
        // A container, so the identifier names the section and leaves the Edit buttons inside it their own.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.info")
    }

    // MARK: - Sections

    /// "Only you see this" and, once MORE-1's editor is in, "New field".
    private var rememberFooter: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            FooterNote(text: "clientRecord.remember.footnote", icon: .lock)
            if let onNewField {
                Button(action: onNewField) { Label { Text("clientRecord.remember.newField") } icon: {
                    Image(icon: .plus)
                } }
                .buttonStyle(.belloLink)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("clientRecord.remember.newField")
            }
        }
        .padding(.top, Spacing.sm)
    }

    private var details: some View {
        let client = snapshot.client
        return ListCard(dividerInset: Spacing.md) {
            if let phone = client.phoneE164 {
                infoRow("clientRecord.info.phone", value: BidiIsolate.wrapLeftToRight(phone))
            }
            if let email = client.email {
                infoRow("clientRecord.info.email", value: BidiIsolate.wrapLeftToRight(email))
            }
            if let birthday = client.birthday {
                infoRow("clientRecord.info.birthday", value: formatters.birthday(birthday))
            }
            infoRow("clientRecord.info.since", value: formatters.shortDate(client.createdAt))
        }
        .accessibilityIdentifier("clientRecord.info.detailsCard")
    }

    /// The next booking opens its appointment (reschedule, message, cancel), CLI-07; "Nothing booked" is a label.
    @ViewBuilder
    private var nextBooking: some View {
        if let next = snapshot.nextAppointment {
            NavigationLink(value: AgendaRoute.appointment(id: next.id)) { nextTile }
                .buttonStyle(.plain)
                .accessibilityHint(Text("clientRecord.info.next.openHint"))
                .accessibilityIdentifier("clientProfile.next")
        } else {
            nextTile
        }
    }

    private var nextTile: some View {
        let next = snapshot.nextAppointment
        return VisitTile(
            service: next?.serviceName,
            detail: next.map {
                formatters.dayAndTime(
                    $0.startsAt, now: now,
                    today: LocalizedStringResource("clientProfile.today").resolved(in: locale),
                    tomorrow: LocalizedStringResource("clientProfile.tomorrow").resolved(in: locale)
                )
            },
            emptyText: "clientProfile.next.empty",
            status: next.map { appointment in
                appointment.status == .confirmed
                    ? .init(label: "clientProfile.next.confirmed", style: StatusPalette.confirmed)
                    : .init(label: "clientProfile.next.booked", style: StatusPalette.pending)
            },
            identifier: "clientProfile.next"
        )
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Pieces

    /// One fact on the shared row (D139a). The value stays selectable and its own element, so it can be copied and
    /// the audit finds it by its identifier.
    private func infoRow(_ label: LocalizedStringKey, value: String) -> some View {
        LabeledValueRow(label) {
            Text(verbatim: value)
                .textSelection(.enabled)
                .accessibilityIdentifier("clientRecord.info.value")
        }
    }
}
