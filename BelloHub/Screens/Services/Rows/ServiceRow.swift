//
//  ServiceRow.swift
//  BelloHub
//

import SwiftUI

/// One service in the list: its name and price, its category and length, and a badge for each setting that is on
/// (follow-up, photos, aftercare, patch test, contraindications) and for a service that is switched off. One element
/// for VoiceOver, read in the order a person scans it.
struct ServiceRow: View {
    let service: Service
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            titleLine
            Text(spoken: details, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                badges
            }
        }
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Parts

    /// The name and the price side by side only while both fit whole; otherwise the price under the name
    /// (`LabelValueLayout`, ROW-1): "On request" or "Sesuai permintaan" squeezed a long name at the default size.
    private var titleLine: some View {
        LabelValueLayout(spacing: Spacing.sm) {
            name
            price
        }
    }

    private var name: some View {
        Text(verbatim: service.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var price: some View {
        if let text = priceText {
            text.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var badges: some View {
        if !service.isActive {
            ServiceBadge(text: Text("services.badge.inactive"), style: .inactive)
        }
        if let weeks = service.followUpWeeks {
            ServiceBadge(text: Text(spoken: LocalizedStringResource(
                "services.badge.followUp", defaultValue: "Follow-up \(formatters.weeks(weeks))"
            ), locale: locale))
        }
        if service.remindBeforeAfterPhotos { ServiceBadge(text: Text("services.badge.photos")) }
        if service.aftercareTemplate != nil { ServiceBadge(text: Text("services.badge.aftercare")) }
        if service.requiresPatchTest { ServiceBadge(text: Text("services.badge.patchTest")) }
        if !service.contraindications.isEmpty {
            ServiceBadge(
                text: Text(spoken: LocalizedStringResource(
                    "services.badge.contraindications",
                    defaultValue: "\(service.contraindications.count) contraindications"
                ), locale: locale),
                style: .caution
            )
        }
    }

    // MARK: - Text

    /// "Facial · 60 min", or just the length when the service has no category.
    private var details: String {
        [service.category, formatters.minutes(service.durationMinutes)].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var priceText: Text? {
        switch ServicePriceLine(service) {
        case .none:
            return nil
        case .exact(let amount):
            return Text(verbatim: formatters.money(amount))
        case .startingFrom(let amount):
            return Text(spoken: LocalizedStringResource(
                "services.price.from", defaultValue: "From \(formatters.money(amount))"
            ), locale: locale)
        case .onRequest:
            return Text("services.price.onRequest")
        case .hidden:
            return Text("services.price.hidden")
        }
    }
}
