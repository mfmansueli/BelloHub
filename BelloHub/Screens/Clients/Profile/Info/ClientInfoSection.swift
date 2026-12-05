//
//  ClientInfoSection.swift
//  BelloHub
//

import SwiftUI

/// "About" (D161 A1, A2): what she has noted first, then the treatment plans, contact and details, and her private
/// habits folded in one row. The next booking is the first line of History.
struct ClientInfoSection: View {
    let snapshot: ClientProfileSnapshot
    let aboutRows: [AboutClientRow]
    var highlightedField: String?
    let formatters: Formatters
    let aboutActions: AboutClientActions
    let onEditDetails: () -> Void
    var onOpenPlan: (SessionPlan) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AboutClientCard(rows: aboutRows, highlightedField: highlightedField, actions: aboutActions)
                .padding(.top, Spacing.sm)
            if !snapshot.plans.isEmpty {
                SectionHeader("clientRecord.info.plans")
                ClientPlansSection(snapshot: snapshot, formatters: formatters, onOpen: onOpenPlan)
            }
            SectionHeader(title: "clientRecord.info.details", actionTitle: "clientProfile.edit",
                          action: onEditDetails, actionIdentifier: "clientRecord.info.editDetails")
            details
            HabitsCard(habits: snapshot.habits, source: snapshot.client.source, clientID: snapshot.client.id)
                .padding(.top, Spacing.section)
        }
        // A container, so the identifier names the section and leaves the Edit buttons inside it their own.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.info")
    }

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
