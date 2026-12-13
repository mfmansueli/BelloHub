//
//  VisitLinksCard.swift
//  BelloHub
//

import SwiftUI

/// "After the visit" (the approved prototype, VISIT-2 item 11): "+ Add" in the title's corner notes a reaction already
/// tied to this visit (CV-DP2, D272: one Add per section, in its title); the reactions noted for it as rows of one list
/// card, or one quiet line when none was; then the documents she attached to it, when there are any.
struct VisitLinksCard: View {
    let incidents: [Incident]
    let documents: [ConsentRecord]
    let formatters: Formatters
    let onReportIncident: () -> Void
    /// Opens a reaction note (WORK-03).
    var onOpenIncident: (Incident) -> Void = { _ in }
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(
                "visitDetail.afterVisit",
                trailing: .add(
                    identifier: "visitDetail.reportIncident", hint: Text("visitDetail.incidents.add"),
                    perform: onReportIncident
                ),
                placement: .inline
            )
            if incidents.isEmpty {
                StatusLine(text: Text("visitDetail.incidents.none"), icon: .info)
                    .accessibilityIdentifier("visitDetail.incidents.none")
            } else {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(incidents) { incident in
                        IncidentRow(incident: incident, formatters: formatters, onOpen: { onOpenIncident(incident) })
                    }
                }
            }
            if !documents.isEmpty {
                SectionHeader("visitDetail.documents", placement: .inline)
                    .padding(.top, Spacing.sm)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(documents) { document in documentRow(document) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.links")
    }

    private func documentRow(_ document: ConsentRecord) -> some View {
        // The chip under the text, never beside it (ROW-1).
        ListRowContent(
            title: Text(verbatim: document.displayLabel(kindTitle: document.kind.title.resolved(in: locale)))
        ) {
            Image(icon: document.document == nil ? .document : .paperclip)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
        } details: {
            Text(verbatim: formatters.shortDate(document.effectiveDate))
        } badges: {
            if document.isSigned {
                StatusChip(label: "health.consent.status.signed", style: StatusPalette.confirmed)
            } else {
                StatusChip(label: "health.consent.status.notSigned", style: StatusPalette.pending)
            }
        }
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitDetail.document.\(document.id.uuidString)")
    }
}
