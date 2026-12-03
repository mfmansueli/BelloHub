//
//  AboutClientSheet.swift
//  BelloHub
//

import SwiftUI

/// Everything about the client over the visit form, only to read (board 10H). The record opens from here; the draft
/// stays where it is.
struct AboutClientSheet: View {
    let client: Client
    let summary: BeforeVisitSummary
    let fields: [ClientFieldRows.Row]
    let formatters: Formatters
    let now: Date
    @State private var route: Route?
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    private enum Route: Hashable {
        case record
        case visit(UUID)
    }

    private var title: LocalizedStringResource {
        LocalizedStringResource("clientRecord.about.title", defaultValue: "About \(client.firstName)")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if summary.isEmpty { nothing } else { card }
                    if !fields.isEmpty { fieldList }
                    Button { route = .record } label: { Text("alerts.mailbox.openRecord") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("aboutClient.openRecord")
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
            .accessibilityIdentifier("aboutClient.sheet")
            .navigationTitle(Text(title.localized(in: locale)))
            .navigationSubtitle(Text("clientRecord.about.readOnly"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("aboutClient.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .navigationDestination(item: $route) { route in
                switch route {
                case .record: ClientRecordScreen(clientID: client.id)
                case .visit(let recordID): VisitDetailView(recordID: recordID)
                }
            }
        }
        .presentationDetents([.large])
    }

    private var card: some View {
        BeforeVisitCard(
            summary: summary, firstName: client.firstName, formatters: formatters, now: now, showsAll: true,
            identifier: "aboutClient.summary", onOpenLast: openLast
        )
    }

    private var nothing: some View {
        Text(spoken: LocalizedStringResource(
            "beforeVisit.nothingAbout", defaultValue: "Nothing noted about \(client.firstName) yet."
        ), locale: locale)
        .font(Typography.body)
        .foregroundStyle(Palette.ink2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var fieldList: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(fields) { row in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: row.name).font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
                    if let entry = row.entry {
                        Text(verbatim: RecordEntryText.text(entry, formatters: formatters, locale: locale))
                            .font(Typography.body)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("aboutClient.field.\(row.id)")
            }
        }
        .padding(Spacing.md)
        .belloCard()
    }

    /// Only a written visit has something to read; the notes of another day wait until this one is saved.
    private var openLast: ((BeforeVisitSummary.LastTime) -> Void)? {
        guard case .written = summary.last.first else { return nil }
        return { last in
            if case .written(let visit) = last { route = .visit(visit.id) }
        }
    }
}
