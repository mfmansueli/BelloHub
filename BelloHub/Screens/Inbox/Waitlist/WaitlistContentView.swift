//
//  WaitlistContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 2.9: the time that opened up (hero), the people waiting for that day with an Offer each, everybody else
/// still waiting, and "Offer to everyone". Offers need the server at once; an error says so in a toast (it may be far
/// from the row she tapped) and nothing is half-sent. The chosen-time sheet keeps its own error line, because it stays
/// open.
struct WaitlistContentView: View {
    @State private var viewModel: WaitlistViewModel
    let settings: CalendarSettings
    @Environment(\.locale) private var locale

    init(viewModel: WaitlistViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        TimelineView(.everyMinute) { context in
            let board = viewModel.board(now: context.date)
            if board.isEmpty && !viewModel.isLoading {
                // Nobody waiting: the empty state is the screen and sits in its middle, under the intro.
                CenteredScreen(spacing: Spacing.lg) {
                    intro(board)
                    states(board, now: context.date)
                }
            } else {
                list(board, now: context.date)
            }
        }
        .background(Palette.bg)
        .navigationTitle(Text("waitlist.title"))
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await viewModel.refreshAsync() }
        .task { await viewModel.loadHabits() }
        .belloSheet(item: $viewModel.choosingTimeFor) { entry in
            WaitlistOfferTimeSheet(viewModel: viewModel, entry: entry)
        }
    }

    @ViewBuilder
    private func intro(_ board: WaitlistBoard) -> some View {
        ScreenIntro(board.openTime == nil ? "waitlist.subtitle.none" : "waitlist.subtitle")
        if let text = viewModel.shareText {
            ShareFallbackCard(text: text, identifier: "waitlist.shareFallback")
        }
    }

    private func list(_ board: WaitlistBoard, now: Date) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                intro(board)
                states(board, now: now)
            }
            // A person who is offered, sent or removed leaves the list where she can see it; the first list
            // never animates (docs/09-MOTION.md section 3.10).
            .motionRows(
                ids: (board.forThatDay + board.others).map(\.id), isReady: !viewModel.isLoading
            )
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) {
            if board.offerable.contains(where: { viewModel.match(for: $0, now: now) != nil }) {
                offerAllBar
            }
        }
    }

    // MARK: - States

    @ViewBuilder
    private func states(_ board: WaitlistBoard, now: Date) -> some View {
        if viewModel.isLoading {
            ListLoadingView(rows: 3).accessibilityIdentifier("waitlist.loading")
        } else if board.isEmpty {
            // D125: the list may only be stale and a pull retries it, so a line in the failure tone, not a card.
            if let message = viewModel.syncErrorMessage {
                StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
                    .accessibilityIdentifier("waitlist.syncError")
            }
            EmptyState(icon: .clock, title: "waitlist.empty.title", message: "waitlist.empty.message")
                .accessibilityIdentifier("waitlist.empty")
        } else {
            if let open = board.openTime { hero(open) }
            if board.openTimes.count > 1 { moreTimes(Array(board.openTimes.dropFirst())) }
            if viewModel.isTimeTaken {
                StatusLine(text: Text("waitlist.slotTaken"), icon: .info).accessibilityIdentifier("waitlist.slotTaken")
            }
            if !board.forThatDay.isEmpty {
                SectionHeader(title: "waitlist.section.thatDay")
                people(board.forThatDay, now: now)
                FooterNote(text: "waitlist.footnote", icon: .info)
            }
            if !board.others.isEmpty {
                SectionHeader(title: board.openTime == nil ? "waitlist.section.waiting" : "waitlist.section.others")
                people(board.others, now: now)
            }
        }
    }

    private func hero(_ open: WaitlistBoard.OpenTime) -> some View {
        HeroCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Label {
                    Text(spoken: LocalizedStringResource(
                        "waitlist.freedBy", defaultValue: "Freed by \(BidiIsolate.wrap(open.clientName))"
                    ), locale: locale)
                } icon: {
                    Image(icon: .clock)
                }
                .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                Text(spoken: BidiIsolate.wrapLeftToRight(formatters.time(open.startsAt)), locale: locale)
                    .font(Typography.numeral).foregroundStyle(HeroPalette.ink)
                Text(spoken: "\(formatters.weekdayDayMonth(open.startsAt)) · \(open.serviceName)", locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(HeroPalette.ink)
                Text(spoken: LocalizedStringResource(
                    "waitlist.until",
                    defaultValue: """
                    \(formatters.minutes(open.minutes)) · until \
                    \(BidiIsolate.wrapLeftToRight(formatters.time(open.endsAt)))
                    """
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(HeroPalette.ink2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("waitlist.openTime")
        }
    }

    private func people(_ entries: [WaitlistRequest], now: Date) -> some View {
        ListCard(dividerInset: PersonRowMetrics.dividerInset) {
            ForEach(entries) { entry in
                let match = viewModel.match(for: entry, now: now)
                WaitlistPersonRow(
                    entry: entry, formatters: formatters, canOffer: match != nil,
                    cancelsOften: viewModel.cancelsOften(entry),
                    isOffering: viewModel.offering.contains(entry.id), result: viewModel.result(for: entry, now: now),
                    canOfferAgain: viewModel.canOfferAgain(entry, now: now),
                    fitsAt: match.map(\.startsAt), canChooseTime: viewModel.canChooseTime(for: entry, now: now),
                    canSend: viewModel.canSend, isSent: viewModel.sent.contains(entry.id),
                    onOffer: { viewModel.offer(entry) }, onSend: { viewModel.send(entry) },
                    onChooseTime: { viewModel.beginChoosingTime(for: entry) },
                    onRemove: { viewModel.remove(entry) }
                )
                .motionRow()
            }
        }
    }

    /// HOME-08: the other times that opened up, after the earliest one on the hero card.
    private func moreTimes(_ times: [WaitlistBoard.OpenTime]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "waitlist.section.moreTimes")
            ListCard {
                ForEach(times, id: \.bookingID) { open in
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: "\(formatters.weekdayDayMonth(open.startsAt)), \(formatters.time(open.startsAt))"
                        )
                            .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        Text(spoken: "\(formatters.minutes(open.minutes)) · \(open.serviceName)", locale: locale)
                            .font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.md)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("waitlist.openTime.\(open.bookingID)")
                }
            }
        }
    }

    private var offerAllBar: some View {
        Button { viewModel.offerAll() } label: { Text("waitlist.offerAll") }
            .buttonStyle(.belloPrimary)
            .disabled(!viewModel.offering.isEmpty)
            .accessibilityIdentifier("waitlist.offerAllButton")
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
    }
}

#if DEBUG
#Preview {
    InboxPreviewHost { NavigationStack { WaitlistView() } }
}
#endif
