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
                .onClientMist(nil)
                .navigationTitle(Text("blockList.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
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
            EmptyState(
                icon: .lock, title: "blockList.empty.title", message: "blockList.empty.message",
                actions: [
                    .primary(Text("calendar.toolbar.blockTime"), id: "blockList.emptyAddButton") {
                        agendaSheet = .blockTime(day: nil)
                    }
                ]
            )
            .accessibilityIdentifier("blockList.empty")
            .centeredOnScreen()
        } else {
            ScrollView {
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    ForEach(Array(viewModel.blocks.enumerated()), id: \.element.id) { index, block in
                        row(block, index: index)
                    }
                }
                .environment(\.isOnMist, false)
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .accessibilityIdentifier("blockList.list")
        }
    }

    private func row(_ block: TimeBlock, index: Int) -> some View {
        Button { agendaSheet = .editBlock(block) } label: {
            ListRowContent(
                title: Text(verbatim: formatters.weekdayDayMonth(block.startsAt)), accessories: [.chevron]
            ) {
                IconTile(icon: .lock, area: .agenda)
            } details: {
                Text(spoken: detail(block), locale: locale)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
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
