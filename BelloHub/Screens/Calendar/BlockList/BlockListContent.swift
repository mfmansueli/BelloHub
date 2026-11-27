//
//  BlockListContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the blocks list, which owns its ViewModel.
struct BlockListContent: View {
    @State private var viewModel: BlockListViewModel
    @State private var agendaSheet: AgendaSheet?
    private let settings: CalendarSettings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: BlockListViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("blockList.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("blockList.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button { agendaSheet = .blockTime(day: nil) } label: { Image(icon: .plus) }
                            .accessibilityLabel(Text("calendar.toolbar.blockTime"))
                            .accessibilityIdentifier("blockList.addButton")
                    }
                }
                .agendaSheet(item: $agendaSheet)
        }
        .task { viewModel.startListening() }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
    }

    @ViewBuilder
    private var content: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.startListening() }
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("blockList.error")
        } else if viewModel.isLoading {
            ListLoadingView(rows: 3)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("blockList.loading")
        } else if viewModel.blocks.isEmpty {
            VStack(spacing: Spacing.md) {
                EmptyState(icon: .lock, title: "blockList.empty.title", message: "blockList.empty.message")
                Button { agendaSheet = .blockTime(day: nil) } label: { Text("calendar.toolbar.blockTime") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("blockList.emptyAddButton")
            }
            .padding(Spacing.gutter)
            .frame(maxHeight: .infinity, alignment: .top)
            .accessibilityIdentifier("blockList.empty")
        } else {
            ScrollView {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(viewModel.blocks.enumerated()), id: \.element.id) { index, block in
                        row(block, index: index)
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .accessibilityIdentifier("blockList.list")
        }
    }

    private func row(_ block: TimeBlock, index: Int) -> some View {
        Button { agendaSheet = .editBlock(block) } label: {
            HStack(spacing: Spacing.row) {
                Image(icon: .lock).foregroundStyle(Palette.neutralText).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: formatters.weekdayDayMonth(block.startsAt))
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(spoken: detail(block), locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward).iconFont(13, weight: .semibold)
                    .foregroundStyle(Palette.ink3).flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("blockList.row.\(index)")
    }

    /// "All day · Holiday" or "09:00 – 13:00 · Course".
    private func detail(_ block: TimeBlock) -> String {
        let dayStart = viewModel.days.start(of: block.startsAt)
        let wholeDay = block.startsAt == dayStart && block.endsAt >= viewModel.days.adding(days: 1, to: dayStart)
        let span = wholeDay
            ? String(localized: LocalizedStringResource(
                "blockList.allDay", defaultValue: "All day", locale: formatters.locale
            ))
            : (block.startsAt..<block.endsAt).formatted(
                Date.IntervalFormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                         timeZone: formatters.timeZone).hour().minute()
            )
        return [span, block.reason].compactMap { $0 }.joined(separator: " · ")
    }
}
