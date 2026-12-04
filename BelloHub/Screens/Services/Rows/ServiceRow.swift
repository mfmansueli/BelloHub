//
//  ServiceRow.swift
//  BelloHub
//

import SwiftUI

/// One service in the list: its name and price, then one quiet line with its category, its length and each setting that
/// is on (follow-up, photos, aftercare, patch test). Only what warns is a chip: a service that is switched off, and
/// contraindications (D160: a chip never says the normal). One element for VoiceOver, in the order a person scans it.
struct ServiceRow: View {
    let service: Service
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            titleLine
            Text(spoken: details, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            if warns {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                    badges
                }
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

    private var warns: Bool { !service.isActive || !service.contraindications.isEmpty }

    @ViewBuilder
    private var badges: some View {
        if !service.isActive {
            ServiceBadge(text: Text("services.badge.inactive"), style: .inactive)
        }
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

    /// "Facial · 60 min · Follow-up 4 weeks · Photos"; without a category it starts with the length.
    private var details: String {
        ([service.category, formatters.minutes(service.durationMinutes)] + settings)
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var settings: [String] {
        var words: [LocalizedStringResource] = []
        if let weeks = service.followUpWeeks {
            words.append(LocalizedStringResource(
                "services.badge.followUp", defaultValue: "Follow-up \(formatters.weeks(weeks))"
            ))
        }
        if service.remindBeforeAfterPhotos { words.append("services.badge.photos") }
        if service.aftercareTemplate != nil { words.append("services.badge.aftercare") }
        if service.requiresPatchTest { words.append("services.badge.patchTest") }
        return words.map { $0.resolved(in: locale) }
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
