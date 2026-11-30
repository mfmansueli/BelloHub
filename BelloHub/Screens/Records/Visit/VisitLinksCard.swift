//
//  VisitLinksCard.swift
//  BelloHub
//

import SwiftUI

/// "After the visit" (the approved prototype, VISIT-2 item 11): the reactions noted for this visit as rows of one list
/// card, ending in "+ Log a reaction", which notes one already tied to this visit; then the documents she attached to
/// it, when there are any. No empty line: the add row is the next step when nothing was noted.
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
            sectionTitle("visitDetail.afterVisit")
            ListCard(dividerInset: Spacing.md) {
                ForEach(incidents) { incident in
                    IncidentRow(incident: incident, formatters: formatters, onOpen: { onOpenIncident(incident) })
                }
                Button(action: onReportIncident) { AddRowLabel(title: "visitDetail.incidents.add") }
                    .buttonStyle(.plain)
                    .padding(.horizontal, Spacing.md)
                    .accessibilityIdentifier("visitDetail.reportIncident")
            }
            if !documents.isEmpty {
                sectionTitle("visitDetail.documents")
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

    private func sectionTitle(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(Typography.section)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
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
