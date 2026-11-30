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
            header("clientRecord.remember.title", action: "clientProfile.knowledge.edit",
                   identifier: "clientProfile.knowledgeEditButton", perform: onEditKnowledge)
            KnowledgeSummaryCard(client: snapshot.client, fields: fields, formatters: formatters,
                                 onEdit: onEditKnowledge, onFill: onFillField)
            rememberFooter
            header("clientRecord.info.details", action: "clientProfile.edit",
                   identifier: "clientRecord.info.editDetails", perform: onEditDetails)
            details
            header("clientProfile.next", action: "clientRecord.info.book", identifier: "clientRecord.info.book",
                   perform: onBook)
            nextBooking
            if !snapshot.plans.isEmpty {
                Text("clientRecord.info.plans")
                    .font(Typography.section)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, Spacing.section)
                    .padding(.bottom, Spacing.row)
                ClientPlansSection(snapshot: snapshot, formatters: formatters, onOpen: onOpenPlan)
            }
            habitsHeader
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
                row("clientRecord.info.phone", value: BidiIsolate.wrapLeftToRight(phone))
            }
            if let email = client.email {
                row("clientRecord.info.email", value: BidiIsolate.wrapLeftToRight(email))
            }
            if let birthday = client.birthday {
                row("clientRecord.info.birthday", value: formatters.birthday(birthday))
            }
            row("clientRecord.info.since", value: formatters.shortDate(client.createdAt))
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
            title: "clientProfile.next",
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

    private var habitsHeader: some View {
        // The title and "Private" share the line only while both fit whole (ROW-1).
        LabelValueLayout {
            Text("clientProfile.habits.title")
                .font(Typography.section)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Label { Text("clientProfile.habits.private") } icon: { Image(icon: .lock) }
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
        }
        .padding(.top, Spacing.section)
        .padding(.bottom, Spacing.row)
    }

    // MARK: - Pieces

    /// A section title with its action, on the shared header (its action carries the identifier).
    private func header(
        _ title: LocalizedStringKey, action: LocalizedStringResource, identifier: String,
        perform: @escaping () -> Void
    ) -> some View {
        SectionHeader(title: title, actionTitle: action, action: perform, actionIdentifier: identifier)
    }

    /// Label and value side by side only while both fit whole; otherwise the value under its label (ROW-1): an
    /// e-mail or "12 de setembro de 1990" squeezed the label at the default size.
    private func row(_ label: LocalizedStringKey, value: String) -> some View {
        LabelValueLayout(spacing: Spacing.md) {
            Text(label).font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: value).font(Typography.body).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                // Selectable text stays its own accessibility element; the identifier names it for the audit.
                .accessibilityIdentifier("clientRecord.info.value")
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .padding(.horizontal, Spacing.md)
        .accessibilityElement(children: .combine)
    }
}
