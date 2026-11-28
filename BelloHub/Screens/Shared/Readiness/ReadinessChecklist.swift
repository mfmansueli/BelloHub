//
//  ReadinessChecklist.swift
//  BelloHub
//

import SwiftUI

/// What her booking page needs, as one list of `ChecklistRow`s (D115): the setup's Ready step shows it before she
/// has a workspace, Booking page shows it until her page is online, and both read the same `BookingReadiness`. Every
/// row opens the screen (or sheet) that sets it; the screen says which (`opens`).
struct ReadinessChecklist: View {
    /// What a row opens: an action (a sheet, a pushed screen), a More route, or nothing.
    enum Opens {
        case action(() -> Void)
        case route(MoreRoute)
    }

    /// What the rows show beside their state.
    struct Values {
        /// `bellohub.app/ana`, or nil before she has a link.
        var link: String?
        var linkCheck = BookingReadiness.LinkCheck.unknown
        var setup: BookingSetup
        var serviceCount: Int
        /// "Mon to Fri · 09:00 – 18:00".
        var hours: String
        /// Her WhatsApp number as clients read it; nil: none.
        var whatsApp: String?
    }

    let readiness: BookingReadiness
    let values: Values
    /// `onboarding.ready` or `bookingSettings.requirements`: rows are `<prefix>.<item>Row`.
    let identifierPrefix: String
    let opens: (BookingReadiness.Item) -> Opens?

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(readiness.entries, id: \.item) { entry in
                wrapped(entry.item) { row(entry) }
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Rows

    @ViewBuilder
    private func wrapped(_ item: BookingReadiness.Item, @ViewBuilder label: () -> ChecklistRow) -> some View {
        let identifier = "\(identifierPrefix).\(item.rawValue)Row"
        switch opens(item) {
        case .action(let action):
            Button(action: action, label: label).buttonStyle(.plain).accessibilityIdentifier(identifier)
        case .route(let route):
            NavigationLink(value: route, label: label).buttonStyle(.plain).accessibilityIdentifier(identifier)
        case nil:
            label().accessibilityIdentifier(identifier)
        }
    }

    private func row(_ entry: BookingReadiness.Entry) -> ChecklistRow {
        let status = Self.status(entry.state)
        let opensSomething = opens(entry.item) != nil
        switch entry.item {
        case .link:
            return ChecklistRow(
                icon: .link, title: Text("readiness.link"),
                value: values.link.map { Text(verbatim: $0) },
                note: linkNote?.text, noteColor: linkNote?.color ?? Palette.ink2, status: status,
                showsChevron: opensSomething
            )
        case .place:
            let mode = values.setup.resolvedWorkplaceMode
            return ChecklistRow(
                icon: mode == .clientHomes ? .homeVisit : .mapPin, title: Text("readiness.place"),
                value: placeValue.map { Text(verbatim: $0) },
                note: placeValue == nil ? Text(Self.placeHint(mode)) : nil, status: status,
                showsChevron: opensSomething
            )
        case .services:
            return ChecklistRow(
                icon: .scissors, title: Text("readiness.services"),
                value: values.serviceCount > 0 ? Text("readiness.services.count \(values.serviceCount)") : nil,
                note: values.serviceCount > 0 ? nil : Text("bookingSettings.requirements.servicesMissing"),
                noteColor: Palette.roseText, status: status, showsChevron: opensSomething
            )
        case .hours:
            return ChecklistRow(
                icon: .clock, title: Text("readiness.hours"), value: Text(spoken: values.hours, locale: locale),
                note: entry.state == .attention ? Text("readiness.hours.suggested") : nil, status: status,
                showsChevron: opensSomething
            )
        case .whatsApp:
            return ChecklistRow(
                icon: .chat, title: Text("clientWhatsApp.title"),
                value: values.whatsApp.map { Text(verbatim: $0) },
                note: values.whatsApp == nil ? Text("readiness.whatsApp.optional") : nil, status: status,
                showsChevron: opensSomething
            )
        }
    }

    // MARK: - Words

    private var linkNote: (text: Text, color: Color)? {
        switch values.linkCheck {
        case .available: (Text("shareLink.address.available"), Palette.sageText)
        case .taken: (Text("readiness.link.taken"), Palette.coralText)
        case .checking: (Text("shareLink.address.checking"), Palette.ink2)
        case .unknown: values.link == nil ? (Text("readiness.link.missing"), Palette.roseText) : nil
        }
    }

    /// Her place, the area she covers, or both, by her mode ("Rua Augusta 1200, São Paulo · Zona Sul").
    private var placeValue: String? {
        let setup = values.setup
        let mode = setup.resolvedWorkplaceMode
        let address = mode.hasPlace ? setup.location.flatMap { location in
            BusinessLocationFormat.isComplete(location) ? BusinessLocationFormat.oneLine(location) : nil
        } : nil
        let area = mode.visitsHomes ? setup.serviceArea.flatMap { $0.isEmpty ? nil : $0 } : nil
        let parts = [address, area].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    static func placeHint(_ mode: WorkplaceMode) -> LocalizedStringKey {
        switch mode {
        case .studio: "readiness.place.hint.studio"
        case .clientHomes: "readiness.place.hint.clientHomes"
        case .both: "readiness.place.hint.both"
        }
    }

    static func status(_ state: BookingReadiness.State) -> ChecklistRow.Status {
        switch state {
        case .done: .done
        case .attention: .attention
        case .missing: .missing
        case .open: .open
        }
    }
}
