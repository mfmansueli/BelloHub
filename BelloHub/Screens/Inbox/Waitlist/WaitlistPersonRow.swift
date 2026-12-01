//
//  WaitlistPersonRow.swift
//  BelloHub
//

import SwiftUI

/// One person on the waitlist: name, when they asked and for what, and Offer; once the server holds the time, "Offered
/// until …" and Send, which opens WhatsApp with the offer and its link. These are actions, so they are secondary
/// buttons at their own width, never chips (D108). A swipe is not available inside a card, so Remove sits in the row's
/// context menu and its VoiceOver actions.
struct WaitlistPersonRow: View {
    let entry: WaitlistRequest
    let formatters: Formatters
    let canOffer: Bool
    var cancelsOften = false
    let isOffering: Bool
    let result: WaitlistViewModel.OfferResult?
    /// HOME-05: the earlier offer's hold ran out without a booking.
    var canOfferAgain = false
    /// HOME-08: the open time this person is offered, when several opened up.
    var fitsAt: Date?
    /// HOME-08: no open time fits their days; she can offer one of her choice.
    var canChooseTime = false
    var canSend = false
    var isSent = false
    let onOffer: () -> Void
    var onSend: () -> Void = {}
    var onChooseTime: () -> Void = {}
    let onRemove: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        // The row's layout (ROW-1): the action under the text, never a column that squeezed the name.
        HStack(alignment: .top, spacing: Spacing.row) {
            Avatar(name: entry.name, id: entry.id)
            VStack(alignment: .leading, spacing: Spacing.sm) {
                texts
                action
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
        .contextMenu {
            Button(role: .destructive, action: onRemove) {
                Label("waitlist.remove", systemImage: Icon.trash.symbolName)
            }
        }
        .accessibilityAction(named: Text("waitlist.remove"), onRemove)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: entry.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text(spoken: detail, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            if cancelsOften { CancelsOftenBadge(identifier: "waitlist.cancelsOften.\(entry.id)") }
            if let fitsAt, result == nil, entry.isWaiting || canOfferAgain {
                Text(spoken: LocalizedStringResource(
                    "waitlist.fitsAt",
                    defaultValue: "Can come \(formatters.weekdayDayMonth(fitsAt)) at \(formatters.time(fitsAt))"
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            if let status { Text(status).font(Typography.metaStrong).foregroundStyle(Palette.sageText) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("waitlist.person.\(entry.id)")
    }

    @ViewBuilder
    private var action: some View {
        if isOffering {
            ProgressView().frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
        } else if canOffer, entry.isWaiting || canOfferAgain, result == nil {
            Button(action: onOffer) { Text(canOfferAgain ? "waitlist.offerAgain" : "waitlist.offer") }
                .buttonStyle(.belloSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("waitlist.offer.\(entry.id)")
        } else if canChooseTime, !isOffered {
            Button(action: onChooseTime) { Text("waitlist.chooseTime.action") }
                .buttonStyle(.belloSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("waitlist.chooseTime.\(entry.id)")
        } else if canSend, case .offered? = result {
            Button(action: onSend) { Text(isSent ? "waitlist.sendAgain" : "waitlist.send") }
                .buttonStyle(.belloSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHint(Text("waitlist.send.hint"))
                .accessibilityIdentifier("waitlist.send.\(entry.id)")
        }
    }

    private var isOffered: Bool {
        if case .offered? = result { true } else { false }
    }

    private var detail: String {
        let asked = String(localized: LocalizedStringResource(
            "waitlist.asked", defaultValue: "Asked \(formatters.dayMonth(entry.createdAt))"
        ).localized(in: locale))
        guard let service = entry.serviceName, !service.isEmpty else { return asked }
        return "\(asked) · \(service)"
    }

    private var status: LocalizedStringResource? {
        switch result {
        case .offered(let until, _)?:
            LocalizedStringResource(
                "waitlist.offeredUntil",
                defaultValue: "Offered until \(BidiIsolate.wrapLeftToRight(formatters.time(until)))"
            ).localized(in: locale)
        case .slotTaken?:
            nil
        case nil:
            entry.status == .offered ? LocalizedStringResource("waitlist.offered").localized(in: locale) : nil
        }
    }
}
