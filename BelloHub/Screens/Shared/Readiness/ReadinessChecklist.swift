//
//  ReadinessChecklist.swift
//  BelloHub
//

import SwiftUI

/// What her booking page needs, as one list of `ChecklistRow`s (D115): the setup's Ready step shows it before she
/// has a workspace, Booking page shows it until her page is online, and both read the same `BookingReadiness`. Every
/// row opens the screen (or sheet) that sets it; the screen says which (`opens`). Booking page lights the rows a Go
/// online found missing (`lit`, D261) and moves VoiceOver to the first (`focus`); each row's scroll id is its item.
struct ReadinessChecklist: View {
    /// What a row opens: an action (a sheet, a pushed screen), a More route, or nothing.
    enum Opens {
        case action(() -> Void)
        case route(MoreRoute)
    }

    /// What the rows show beside their state.
    struct Values {
        /// Her name as her page shows it ("Maria Silva"), or nil while she has none.
        var name: String?
        /// Her business name beside it ("Maria Silva · Studio Bella", MR-BB3); nil where the row shows the name alone.
        var business: String?
        /// "In Account" under the name: where she changes it (MR-BB3). Off on the setup's Ready step.
        var saysWhereNameLives = false
        /// `bellohub.app/ana`, or nil before she has a link.
        var link: String?
        var linkCheck = BookingReadiness.LinkCheck.unknown
        var setup: BookingSetup
        /// Her services, counted and with the reason when none can be booked (`ServicesReadiness`).
        var services: ServicesReadiness
        /// "Mon to Fri · 09:00 – 18:00".
        var hours: String
        /// Her WhatsApp number as clients read it; nil: none.
        var whatsApp: String?
    }

    let readiness: BookingReadiness
    let values: Values
    /// `onboarding.ready` or `bookingSettings.requirements`: rows are `<prefix>.<item>Row`.
    let identifierPrefix: String
    var lit: Set<BookingReadiness.Item> = []
    /// Where VoiceOver goes after a Go online found something missing; nil where nothing moves it (Ready).
    var focus: AccessibilityFocusState<BookingReadiness.Item?>.Binding?
    let opens: (BookingReadiness.Item) -> Opens?

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(readiness.entries, id: \.item) { entry in
                focusable(entry.item) { wrapped(entry.item) { row(entry) } }
                    .id(entry.item)
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Rows

    @ViewBuilder
    private func focusable(_ item: BookingReadiness.Item, @ViewBuilder content: () -> some View) -> some View {
        if let focus {
            content().accessibilityFocused(focus, equals: item)
        } else {
            content()
        }
    }

    @ViewBuilder
    private func wrapped(_ item: BookingReadiness.Item, @ViewBuilder label: () -> ChecklistRow) -> some View {
        let identifier = "\(identifierPrefix).\(item.rawValue)Row"
        switch opens(item) {
        case .action(let action):
            Button(action: action, label: label).buttonStyle(.belloRow).accessibilityIdentifier(identifier)
        case .route(let route):
            NavigationLink(value: route, label: label).buttonStyle(.belloRow).accessibilityIdentifier(identifier)
        case nil:
            label().accessibilityIdentifier(identifier)
        }
    }

    private func row(_ entry: BookingReadiness.Entry) -> ChecklistRow {
        let status = Self.status(entry.state)
        let opensSomething = opens(entry.item) != nil
        let isLit = lit.contains(entry.item)
        switch entry.item {
        case .name:
            return ChecklistRow(
                icon: .user, area: .agenda, title: Text("readiness.name"),
                value: nameValue.map { Text(spoken: $0, locale: locale) },
                note: nameNote, noteColor: Palette.roseText,
                status: status, showsChevron: opensSomething, isLit: isLit
            )
        case .link:
            return ChecklistRow(
                icon: .link, area: .agenda, title: Text("readiness.link"),
                value: values.link.map { Text(verbatim: $0) },
                note: linkNote?.text, noteColor: linkNote?.color ?? Palette.ink2, status: status,
                showsChevron: opensSomething, isLit: isLit
            )
        case .place:
            let mode = values.setup.resolvedWorkplaceMode
            return ChecklistRow(
                icon: mode == .clientHomes ? .homeVisit : .mapPin, area: .agenda, title: Text("readiness.place"),
                value: placeValue.map { Text(verbatim: $0) },
                note: placeValue == nil ? Text(Self.placeHint(mode)) : nil, status: status,
                showsChevron: opensSomething, isLit: isLit
            )
        case .services:
            let words = ReadinessServicesWords(services: values.services, state: entry.state)
            return ChecklistRow(
                icon: .scissors, area: .rest, title: Text("readiness.services"),
                value: words.count.map { Text("readiness.services.count \($0)") },
                note: words.note.map { Text($0.localized(in: locale)) },
                noteColor: words.noteIsWarning ? Palette.roseText : Palette.ink2,
                status: words.status, showsChevron: opensSomething, isLit: isLit
            )
        case .hours:
            return ChecklistRow(
                icon: .clock, area: .agenda, title: Text("readiness.hours"),
                value: Text(spoken: values.hours, locale: locale),
                note: entry.state == .attention ? Text("readiness.hours.suggested") : nil, status: status,
                showsChevron: opensSomething, isLit: isLit
            )
        case .whatsApp:
            return ChecklistRow(
                icon: .chat, area: .messages, title: Text("clientWhatsApp.title"),
                value: values.whatsApp.map { Text(spoken: $0, locale: locale) },
                note: values.whatsApp == nil ? Text("readiness.whatsApp.optional") : nil, status: status,
                showsChevron: opensSomething
            )
        }
    }

    // MARK: - Words

    private var nameValue: String? {
        values.name.map { Self.nameLine(name: $0, business: values.business) }
    }

    private var nameNote: Text? {
        if values.name == nil { return Text("readiness.name.hint") }
        return values.saysWhereNameLives ? Text("readiness.name.inAccount") : nil
    }

    private var linkNote: (text: Text, color: Color)? {
        switch values.linkCheck {
        case .available: (Text("shareLink.address.available"), Palette.sageText)
        case .taken: (Text("readiness.link.taken"), Palette.coralText)
        case .checking: (Text("shareLink.address.checking"), Palette.ink2)
        case .unknown: values.link == nil ? (Text("readiness.link.missing"), Palette.roseText) : nil
        }
    }

    /// Her place, the area she covers, or both, by her mode ("Rua Augusta 1200, São Paulo · Zona Sul").
    private var placeValue: String? { values.setup.placeSummary }

    /// "Maria Silva · Studio Bella" (MR-BB3), or her name alone when there is no business name or it is the same.
    nonisolated static func nameLine(name: String, business: String?) -> String {
        guard let business = business?.trimmingCharacters(in: .whitespacesAndNewlines), !business.isEmpty,
              business != name else { return name }
        return "\(BidiIsolate.wrap(name)) · \(BidiIsolate.wrap(business))"
    }

    /// The name the name row shows: hers, or her business's when she gave only that; nil while both are empty.
    nonisolated static func shownName(displayName: String, businessName: String) -> String? {
        [displayName, businessName].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.first { !$0.isEmpty }
    }

    static func placeHint(_ mode: WorkplaceMode) -> LocalizedStringKey {
        switch mode {
        case .studio: "readiness.place.hint.studio"
        case .clientHomes: "readiness.place.hint.clientHomes"
        case .both: "readiness.place.hint.both"
        }
    }

    nonisolated static func status(_ state: BookingReadiness.State) -> ChecklistRow.Status {
        switch state {
        case .done: .done
        case .attention: .attention
        case .missing: .missing
        case .open: .open
        case .nextStep: .nextStep
        }
    }
}
