//
//  ServiceRow.swift
//  BelloHub
//

import SwiftUI

/// One service in the list, lean (D185, canvas L1): at most three lines. Its name, then its length (or how many options
/// or sessions it has) and its price, then only what needs her: the amber "No price yet" chip when it waits for its
/// value (`ServiceValue`, D256), or a grey line when she switched it off (her own choice, so not a badge). One element
/// for VoiceOver.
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
                Text("services.row.off").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            } else if ServiceValue.isMissing(service) {
                ValueMissingChip().padding(.top, Spacing.xs)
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
        [detail, ServicePriceLine(service).words(formatters: formatters, locale: locale)].compactMap { $0 }
            .joined(separator: " · ")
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
}
