//
//  WaitlistContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 2.9: the time that opened up (hero), the people waiting for that day with an Offer each, everybody else
/// still waiting, and "Offer to everyone". Offers need the server at once; an error says so and nothing is half-sent.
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
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text(board.openTime == nil ? "waitlist.subtitle.none" : "waitlist.subtitle")
                        .font(Typography.body).foregroundStyle(Palette.ink2)
                    if let text = viewModel.shareText {
                        ShareFallbackCard(text: text, identifier: "waitlist.shareFallback")
                    }
                    if let message = viewModel.errorMessage {
                        ErrorNotice(
                            message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissError
                        )
                        .accessibilityIdentifier("waitlist.error")
                    }
                    states(board, now: context.date)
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
                if board.offerable.contains(where: { viewModel.match(for: $0, now: context.date) != nil }) {
                    offerAllBar
                }
            }
        }
        .background(Palette.bg)
        .navigationTitle(Text("waitlist.title"))
        .navigationBarTitleDisplayMode(.large)
        .refreshable { await viewModel.refreshAsync() }
        .confirmationSeal(whenIncreases: viewModel.sent.count)
        .task { await viewModel.loadHabits() }
        .sheet(item: $viewModel.choosingTimeFor) { entry in WaitlistOfferTimeSheet(viewModel: viewModel, entry: entry) }
    }

    // MARK: - States

    @ViewBuilder
    private func states(_ board: WaitlistBoard, now: Date) -> some View {
        if viewModel.isLoading {
            ListLoadingView(rows: 3).accessibilityIdentifier("waitlist.loading")
        } else if board.isEmpty {
            if let message = viewModel.syncErrorMessage {
                ErrorNotice(message: message).accessibilityIdentifier("waitlist.syncError")
            }
            EmptyState(icon: .clock, title: "waitlist.empty.title", message: "waitlist.empty.message")
                .accessibilityIdentifier("waitlist.empty")
        } else {
            if let open = board.openTime { hero(open) }
            if board.openTimes.count > 1 { moreTimes(Array(board.openTimes.dropFirst())) }
            if viewModel.isTimeTaken {
                InlineNotice(style: .warning, title: "waitlist.slotTaken").accessibilityIdentifier("waitlist.slotTaken")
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
                    Text(LocalizedStringResource(
                        "waitlist.freedBy", defaultValue: "Freed by \(BidiIsolate.wrap(open.clientName))"
                    ).localized(in: locale))
                } icon: {
                    Image(icon: .clock)
                }
                .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                Text(verbatim: BidiIsolate.wrapLeftToRight(formatters.time(open.startsAt)))
                    .font(Typography.numeral).foregroundStyle(HeroPalette.ink)
                Text(verbatim: "\(formatters.weekdayDayMonth(open.startsAt)) · \(open.serviceName)")
                    .font(Typography.bodyStrong).foregroundStyle(HeroPalette.ink)
                Text(LocalizedStringResource(
                    "waitlist.until",
                    defaultValue: """
                    \(formatters.minutes(open.minutes)) · until \
                    \(BidiIsolate.wrapLeftToRight(formatters.time(open.endsAt)))
                    """
                ).localized(in: locale))
                .font(Typography.meta).foregroundStyle(HeroPalette.ink2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("waitlist.openTime")
        }
    }

    private func people(_ entries: [WaitlistRequest], now: Date) -> some View {
        ListCard {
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
                        Text(verbatim: "\(formatters.minutes(open.minutes)) · \(open.serviceName)")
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
