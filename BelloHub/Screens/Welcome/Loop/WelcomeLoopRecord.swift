//
//  WelcomeLoopRecord.swift
//  BelloHub
//

import SwiftUI

/// The client's record as the welcome loop fills it (D194): her name with "via your link", then one row a beat (the
/// allergy she wrote on the form, the signed consent, the before and after, the follow-up), each arriving where the
/// piece that flies from her phone lands. Every row has the fixed place `WelcomeLoopGeometry` gives it.
struct WelcomeLoopRecord: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale
    /// The open conversation over the record, when it is at rest: the rows wholly under it draw nothing and are left
    /// out, as every piece that does not show is.
    var coveredBy: CGRect?

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        ZStack(alignment: .topLeading) {
            row(.recordHeader, at: Places.recordHeaderRect) { header }
            row(.rememberLabel, at: Places.rememberRect) { remember }
            allergy
            row(.documentRow, at: Places.documentRect) { documentRow }
            row(.photoRow, at: Places.photoRect, anchor: .topLeading) {
                WelcomeLoopCompare(position: 0.5, sample: sample, scale: scale)
                    .clipShape(RoundedRectangle(cornerRadius: scale(Radius.control), style: .continuous))
            }
            row(.followUpRow, at: Places.followUpRect) { followUpRow }
        }
    }

    /// A row at its place, moved by its track: left out while it does not show, and while the open conversation
    /// covers it whole.
    @ViewBuilder
    private func row(
        _ part: WelcomeLoopPart, at rect: CGRect, anchor: UnitPoint = .center, @ViewBuilder _ content: () -> some View
    ) -> some View {
        let frame = WelcomeLoopTracks.frame(part, at: time)
        if frame.isShown, !(coveredBy?.contains(rect) ?? false) {
            content().loopPiece(rect, frame, anchor: anchor, scale: scale)
        }
    }

    private var header: some View {
        HStack(spacing: scale(12)) {
            Avatar(name: sample.client, id: sample.client, size: scale(52))
            VStack(alignment: .leading, spacing: scale(2)) {
                Text(sample.client)
                    .font(WelcomeLoopTypography.serif(scale(24)))
                    .foregroundStyle(Palette.ink)
                Text(sample.visitLine)
                    .font(WelcomeLoopTypography.sans(scale(13)))
                    .foregroundStyle(Palette.ink2)
                chip(sample.viaLink, icon: .link, ink: IconTile.Area.agenda.icon, wash: IconTile.Area.agenda.wash)
                    .padding(.top, scale(4))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var remember: some View {
        Text(sample.remember)
            .font(WelcomeLoopTypography.sans(scale(12), weight: .semibold))
            .foregroundStyle(Palette.ink2)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: scale(Places.rememberLabel), alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The flag pops at its leading end, and a ring answers once around it.
    private var allergy: some View {
        let flag = WelcomeLoopTracks.frame(.allergyFlag, at: time)
        let ring = WelcomeLoopTracks.frame(.allergyRing, at: time)
        let lane = CGRect(
            x: Places.cardInset + Places.rememberLabel + Places.columnGap, y: Places.rememberRect.minY,
            width: Places.rememberRect.maxX - Places.cardInset - Places.rememberLabel - Places.columnGap,
            height: Places.rememberRow
        )
        return ZStack {
            if flag.isShown {
                allergyFlag
                    .overlay {
                        if ring.isShown {
                            Capsule()
                                .stroke(Palette.coralText, lineWidth: scale(2))
                                .scaleEffect(ring.scaleX)
                                .opacity(ring.opacity)
                        }
                    }
                    .loopMoved(flag, anchor: .leading, scale: scale)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .loopPiece(lane, scale: scale)
    }

    private var allergyFlag: some View {
        HStack(spacing: scale(5)) {
            Text(verbatim: "!")
                .font(WelcomeLoopTypography.sans(scale(10), weight: .bold))
                .frame(width: scale(15), height: scale(15))
                .overlay(Circle().stroke(Palette.coralText, lineWidth: scale(1.5)))
            Text(sample.allergy)
                .font(WelcomeLoopTypography.sans(scale(12), weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(Palette.coralText)
        .padding(.horizontal, scale(9))
        .frame(height: scale(24))
        .background(Palette.coralBg, in: Capsule())
    }

    private var documentRow: some View {
        HStack(spacing: scale(Places.columnGap)) {
            IconTile(icon: .document, area: .forms, side: scale(32))
            VStack(alignment: .leading, spacing: 0) {
                Text(sample.consentTitle)
                    .font(WelcomeLoopTypography.sans(scale(15), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                done(sample.signed)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            WelcomeLoopSignatureShape()
                .stroke(Palette.ink, style: StrokeStyle(lineWidth: scale(1.4), lineCap: .round, lineJoin: .round))
                .environment(\.layoutDirection, .leftToRight)
                .scaleEffect(x: scale.isRightToLeft ? -1 : 1)
                .padding(.horizontal, scale(5))
                .padding(.vertical, scale(3))
                .frame(width: scale(Places.signatureThumb.width), height: scale(Places.signatureThumb.height))
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: scale(9), style: .continuous))
        }
    }

    private var followUpRow: some View {
        HStack(spacing: scale(Places.columnGap)) {
            IconTile(icon: .chat, area: .messages, side: scale(32))
            VStack(alignment: .leading, spacing: 0) {
                Text(sample.followUp)
                    .font(WelcomeLoopTypography.sans(scale(15), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                ZStack(alignment: .leading) {
                    let ready = WelcomeLoopTracks.frame(.followUpReady, at: time)
                    let sent = WelcomeLoopTracks.frame(.followUpSent, at: time)
                    if ready.isShown {
                        Text(sample.messageReady)
                            .font(WelcomeLoopTypography.sans(scale(13)))
                            .foregroundStyle(Palette.ink2)
                            .opacity(ready.opacity)
                    }
                    if sent.isShown { done(sample.messageSent).opacity(sent.opacity) }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            WelcomeLoopSendButton(scale: scale)
                .scaleEffect(WelcomeLoopTracks.frame(.followUpButton, at: time).scaleX)
        }
    }

    /// A finished step: a check and its words, in sage.
    private func done(_ text: String) -> some View {
        HStack(spacing: scale(4)) {
            Image(icon: .check).font(WelcomeLoopTypography.sans(scale(11), weight: .bold))
            Text(text).font(WelcomeLoopTypography.sans(scale(13), weight: .semibold))
        }
        .foregroundStyle(Palette.sageText)
    }

    private func chip(_ text: String, icon: Icon, ink: Color, wash: Color) -> some View {
        HStack(spacing: scale(5)) {
            Image(icon: icon).font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
            Text(text).font(WelcomeLoopTypography.sans(scale(12), weight: .semibold))
        }
        .foregroundStyle(ink)
        .padding(.horizontal, scale(9))
        .frame(height: scale(24))
        .background(wash, in: Capsule())
    }
}
