//
//  ServiceRow.swift
//  BelloHub
//

import SwiftUI

/// One service in the list, lean (D182): its name, then its length (or how many options or sessions it has) and its
/// price. The settings that used to show as chips (follow-up, photos, aftercare) live inside the service now; only a
/// service that is switched off still says so, because it no longer shows on her page. One element for VoiceOver.
struct ServiceRow: View {
    let service: Service
    /// The name to show: a package shows its service's name today (`PackageRules.title`).
    var title: String?
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: title ?? service.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(spoken: details, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            if !service.isActive {
                ServiceBadge(text: Text("services.badge.inactive"), style: .inactive).padding(.top, Spacing.xs)
            }
        }
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Text

    /// "60 min · $150", "8 options · From $40" or "10 sessions · $1,200".
    private var details: String {
        [detail, price].compactMap { $0 }.joined(separator: " · ")
    }

    private var detail: String {
        switch ServiceRowDetail(service) {
        case .minutes(let minutes):
            formatters.minutes(minutes)
        case .options(let count):
            LocalizedStringResource("services.row.options", defaultValue: "\(count) options").resolved(in: locale)
        case .sessions(let count):
            LocalizedStringResource("services.row.sessions", defaultValue: "\(count) sessions").resolved(in: locale)
        }
    }

    private var price: String? {
        switch ServicePriceLine(service) {
        case .none:
            nil
        case .exact(let amount):
            formatters.money(amount)
        case .startingFrom(let amount):
            LocalizedStringResource("services.price.from", defaultValue: "From \(formatters.money(amount))")
                .resolved(in: locale)
        case .onRequest:
            LocalizedStringResource("services.price.onRequest").resolved(in: locale)
        case .hidden:
            LocalizedStringResource("services.price.hidden").resolved(in: locale)
        }
    }
}
