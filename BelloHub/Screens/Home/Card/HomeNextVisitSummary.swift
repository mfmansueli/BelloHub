//
//  HomeNextVisitSummary.swift
//  BelloHub
//

import SwiftUI

/// What to read before the visit on Home's card (CV-NT12): allergies and sensitivities (always whole), what to
/// remember, the note she wrote for this visit, and, until the visit starts, the last time. It opens the visit, where
/// "Before you start" is whole. Draws nothing with nothing to say.
struct HomeNextVisitSummary: View {
    let appointmentID: UUID
    let summary: BeforeVisitSummary
    /// The note for this visit (D318); nil when there is none.
    var note: String?
    let showsLastTime: Bool
    /// False at the accessibility sizes, where there is no card.
    let isOnHero: Bool
    let formatters: Formatters

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let shown = 2
    private static let barWidth: CGFloat = 3

    var body: some View {
        let lines = summary.brief(limit: Self.shown, in: locale)
        let last = lastLine
        let note = visitNote
        if !lines.isEmpty || last != nil || note != nil {
            NavigationLink(value: AgendaRoute.appointment(id: appointmentID)) {
                VStack(alignment: .leading, spacing: Spacing.row) {
                    if !lines.isEmpty { important(lines) }
                    if let note { noteLine(note) }
                    if let last { lastTime(last) }
                }
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("home.next.summary")
        }
    }

    private func important(_ lines: [String]) -> some View {
        layout {
            Image(icon: summary.startsWithAlert ? .alert : .user)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(iconInk)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(spoken: line, locale: locale)
                        .font(Typography.metaStrong)
                        .foregroundStyle(ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func noteLine(_ note: String) -> some View {
        layout {
            Image(icon: .register)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(ink)
                .accessibilityHidden(true)
            Text(verbatim: note)
                .font(Typography.meta)
                .foregroundStyle(ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityIdentifier("home.next.note")
    }

    private var visitNote: String? {
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    /// With a bar in the clients' color (D158) at its start.
    private func lastTime(_ words: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("home.next.lastTime")
                .font(Typography.metaStrong)
                .foregroundStyle(isOnHero ? HeroPalette.clients : Palette.ink2)
            Text(spoken: words, locale: locale)
                .font(Typography.meta)
                .foregroundStyle(ink)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.leading, Spacing.row)
        .overlay(alignment: .leading) {
            Capsule().fill(isOnHero ? HeroPalette.clients : IconTile.Area.clients.icon).frame(width: Self.barWidth)
        }
    }

    private var lastLine: String? {
        showsLastTime ? summary.lastWords(in: locale, list: formatters.list) : nil
    }

    /// At the accessibility sizes the icon goes over the words, as in `InlineNotice`: beside them it takes the width a
    /// long word needs ("Sensibilidades").
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.sm))
    }

    private var ink: Color { isOnHero ? HeroPalette.ink : Palette.ink }

    private var iconInk: Color {
        guard summary.startsWithAlert else { return ink }
        return isOnHero ? HeroPalette.alert : Palette.coralText
    }
}
