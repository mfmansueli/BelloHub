//
//  PatchTestRow.swift
//  BelloHub
//

import SwiftUI

/// One patch test: the product, when and where it was tried and for how long the skin was watched, and the result as
/// a chip with a word (never color alone). Tapping it opens the test to change it (CLI-05). One element for VoiceOver,
/// with a hint that says what the tap does. The chip sits under the text (`ListRowContent`, ROW-1).
struct PatchTestRow: View {
    let patchTest: PatchTest
    let formatters: Formatters
    let identifier: String
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: patchTest.product), accessories: [.chevron]) {
                IconTile(icon: .drop, area: .forms)
            } details: {
                Text(spoken: detail, locale: locale)
            } badges: {
                chip
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("health.patch.openHint"))
        .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private var chip: some View {
        switch patchTest.result {
        case .noReaction: StatusChip(label: "health.patch.result.none", style: StatusPalette.confirmed)
        case .mildReaction: StatusChip(label: "health.patch.result.mild", style: StatusPalette.pending)
        case .reaction: StatusChip(label: "health.patch.result.reaction", style: StatusPalette.attention)
        case nil: StatusChip(label: "health.patch.result.later", style: StatusPalette.pending)
        }
    }

    /// "Jul 20 · Inner arm, 24 hr": the date, the area when there is one, and how long it was watched. A test saved
    /// with "Check later" says when it is ready to check instead.
    private var detail: String {
        if patchTest.isWaiting {
            let when = formatters.dateTime(patchTest.checkAt)
            return String(localized: LocalizedStringResource(
                "health.patch.detailWaiting", defaultValue: "Ready to check on \(when)"
            ).localized(in: locale))
        }
        let date = formatters.shortDate(patchTest.testedAt)
        let hours = formatters.duration(minutes: patchTest.observedHours * 60)
        let resource: LocalizedStringResource
        if let area = patchTest.area, !area.isEmpty {
            resource = LocalizedStringResource(
                "health.patch.detail", defaultValue: "\(date) · \(BidiIsolate.wrap(area)), \(hours)"
            )
        } else {
            resource = LocalizedStringResource("health.patch.detailNoArea", defaultValue: "\(date) · \(hours)")
        }
        return String(localized: resource.localized(in: locale))
    }
}
