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
    let onEditDetails: () -> Void
    let onBook: () -> Void
    var fields: [ClientFieldRows.Row] = []
    var fieldSources: [String: Date] = [:]
    var highlightedField: String?
    let aboutActions: AboutClientActions
    var onOpenPlan: (SessionPlan) -> Void = { _ in }
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AboutClientCard(
                client: snapshot.client, fields: fields, fieldSources: fieldSources, formatters: formatters,
                highlightedField: highlightedField, actions: aboutActions
            )
            .padding(.top, Spacing.sm)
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

    private var details: some View {
        let client = snapshot.client
        return ListCard(dividerInset: Spacing.md) {
            if let phone = client.phoneE164 {
                copyRow("clientRecord.info.phone", value: PhoneFormatter.plain(phone))
            }
            if let email = client.email {
                copyRow("clientRecord.info.email", value: email)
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
                .buttonStyle(.belloRow)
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

    /// Her phone and e-mail: what she copies is the plain text, so pasted in a phone field it is the same number.
    private func copyRow(_ label: LocalizedStringKey, value: String) -> some View {
        LabeledValueRow(label) {
            LeftToRightText(value)
                .accessibilityIdentifier("clientRecord.info.value")
        }
    }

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
