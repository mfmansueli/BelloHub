//
//  WelcomeLoopAgenda.swift
//  BelloHub
//

import SwiftUI

/// The first frame of the welcome loop: today's agenda with three visits and a free 10:00 (D194). The time the client
/// taps on her page lands in the free box, which turns into her booking with the link's icon; then the other rows step
/// back and the booking becomes the record (`WelcomeLoopRecord`). Laid out in design points of fixed height, so the
/// pieces that fly in land on their rows.
struct WelcomeLoopAgenda: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        let rest = WelcomeLoopTracks.frame(.agendaRest, at: time)
        VStack(spacing: 0) {
            stepsBack(rest, height: Places.agendaHeader) { header }
            stepsBack(rest, height: Places.agendaRow) { row(index: 0) }
            bookedRow(rest: rest)
            stepsBack(rest, height: Places.agendaRow) { row(index: 1) }
        }
        .padding(.top, scale(Places.agendaTopInset))
        .padding(.horizontal, scale(Places.cardInset))
        .padding(.bottom, scale(Places.agendaBottomInset))
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: scale(Places.columnGap)) {
            Text(sample.today)
                .font(WelcomeLoopTypography.serif(scale(24)))
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(sample.agendaDay)
                .font(WelcomeLoopTypography.sans(scale(13)))
                .foregroundStyle(Palette.ink2)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(height: scale(Places.agendaHeader))
    }

    /// A visit of the day: time, picture, name and service.
    private func row(index: Int) -> some View {
        HStack(spacing: scale(Places.columnGap)) {
            timeLabel(sample.agendaTimes[index == 0 ? 0 : 2])
            person(sample.otherClients[index], service: sample.otherServices[index])
        }
        .frame(height: scale(Places.agendaRow))
        .overlay(alignment: .top) { if index == 1 { separator } }
    }

    /// 10:00: free, then hers.
    private func bookedRow(rest: WelcomeLoopFrame) -> some View {
        HStack(spacing: scale(Places.columnGap)) {
            stepsBack(rest, width: Places.timeColumn) { timeLabel(sample.agendaTimes[1]) }
            ZStack(alignment: .leading) {
                let free = WelcomeLoopTracks.frame(.freeBox, at: time)
                if free.isShown { freeBox.opacity(free.opacity) }
                let wash = WelcomeLoopTracks.frame(.bookedWash, at: time)
                if wash.isShown {
                    RoundedRectangle(cornerRadius: scale(Radius.control), style: .continuous)
                        .fill(IconTile.Area.agenda.wash)
                        .padding(.vertical, scale(4))
                        .padding(.horizontal, -scale(8))
                        .opacity(wash.opacity)
                }
                let booked = WelcomeLoopTracks.frame(.bookedRow, at: time)
                if booked.isShown { bookedContent.loopMoved(booked, scale: scale) }
            }
        }
        .frame(height: scale(Places.agendaRow))
        .overlay(alignment: .top) { if rest.isShown { separator.loopMoved(rest, scale: scale) } }
    }

    /// A part of the agenda that steps back while the booking becomes the record. Once gone it leaves only its place,
    /// so the booked row stays where the pieces land, and no hidden copy of its words lies under the record (the
    /// snapshot sweep cannot tell a hidden word under a shown one from an overlap, and the stage draws only what
    /// shows).
    @ViewBuilder
    private func stepsBack(
        _ rest: WelcomeLoopFrame, width: CGFloat? = nil, height: CGFloat? = nil, @ViewBuilder _ part: () -> some View
    ) -> some View {
        if rest.isShown {
            part().loopMoved(rest, scale: scale)
        } else {
            Color.clear.frame(width: width.map { scale($0) }, height: height.map { scale($0) })
        }
    }

    private var freeBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(sample.free)
                .font(WelcomeLoopTypography.sans(scale(15), weight: .semibold))
                .foregroundStyle(Palette.ink)
            Text(sample.freeLength).font(WelcomeLoopTypography.sans(scale(14))).foregroundStyle(Palette.ink2)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.leading, scale(12))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: scale(Radius.segment), style: .continuous)
                .strokeBorder(Palette.hairline, style: StrokeStyle(lineWidth: scale(1.5), dash: [scale(4), scale(3)]))
        }
        .padding(.vertical, scale(8))
    }

    private var bookedContent: some View {
        HStack(spacing: scale(Places.columnGap)) {
            person(sample.client, service: sample.service)
            IconTile(icon: .link, area: .agenda, side: scale(26))
        }
    }

    private func person(_ name: String, service: String) -> some View {
        HStack(spacing: scale(Places.columnGap)) {
            Avatar(name: name, id: name, size: scale(32))
            VStack(alignment: .leading, spacing: 0) {
                Text(name).font(WelcomeLoopTypography.sans(scale(15), weight: .semibold)).foregroundStyle(Palette.ink)
                Text(service).font(WelcomeLoopTypography.sans(scale(13))).foregroundStyle(Palette.ink2)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func timeLabel(_ text: String) -> some View {
        Text(text)
            .font(WelcomeLoopTypography.sans(scale(15), weight: .semibold).monospacedDigit())
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(width: scale(Places.timeColumn), alignment: .leading)
    }

    private var separator: some View {
        Rectangle()
            .fill(Palette.hairline)
            .frame(height: 1)
            .padding(.leading, scale(Places.timeColumn + Places.columnGap))
    }
}
