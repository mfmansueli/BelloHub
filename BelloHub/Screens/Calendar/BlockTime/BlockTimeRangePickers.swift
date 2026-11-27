//
//  BlockTimeRangePickers.swift
//  BelloHub
//

import SwiftUI

/// "Several days in a row" in Block time (WORK-13): a From and an Until date, and how many days that closes. A holiday
/// longer than the fourteen day chips, or a stretch months ahead.
struct BlockTimeRangePickers: View {
    let viewModel: BlockTimeViewModel
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: 0) {
            DatePicker(
                selection: Binding(
                    get: { viewModel.rangeStart }, set: { viewModel.setRange(start: $0, end: viewModel.rangeEnd) }
                ),
                displayedComponents: .date
            ) { Text("blockTime.from").font(Typography.body).foregroundStyle(Palette.ink) }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("blockTime.rangeFrom")
            Divider().overlay(Palette.hairline)
            DatePicker(
                selection: Binding(
                    get: { viewModel.rangeEnd }, set: { viewModel.setRange(start: viewModel.rangeStart, end: $0) }
                ),
                in: viewModel.rangeStart...,
                displayedComponents: .date
            ) { Text("blockTime.until").font(Typography.body).foregroundStyle(Palette.ink) }
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("blockTime.rangeUntil")
            Text(spoken: LocalizedStringResource(
                "blockTime.range.count", defaultValue: "\(viewModel.chosenDays.count) days"
            ), locale: locale)
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Spacing.sm)
            .accessibilityIdentifier("blockTime.rangeCount")
        }
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
        .tint(Palette.roseText)
        .padding(.horizontal, Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
    }
}
