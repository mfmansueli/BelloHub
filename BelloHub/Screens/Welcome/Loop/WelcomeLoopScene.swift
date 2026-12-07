//
//  WelcomeLoopScene.swift
//  BelloHub
//

import SwiftUI

/// One moment of the welcome loop's stage (D194): every piece at `time`, stacked as the canvas stacked them (the card,
/// the agenda and the record on it, the seal, the client's phone, the camera, the before and after, the conversation,
/// the pieces that fly between them, and her finger on top). Pieces that are not on screen are left out, so a moment
/// draws only what shows. Decorative and hidden from VoiceOver: the stage's summary says what it shows.
struct WelcomeLoopScene: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale
    @Environment(\.motionPolicy) private var policy

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        ZStack(alignment: .topLeading) {
            card
            WelcomeLoopAgenda(time: time, sample: sample, scale: scale)
                .loopPiece(
                    CGRect(x: 0, y: Places.cardTop, width: Places.width, height: Places.agendaHeight), scale: scale
                )
            WelcomeLoopRecord(time: time, sample: sample, scale: scale, coveredBy: chatCover)
            seal
            piece(.clientPhone, Places.clientPhone, anchor: .topLeading) {
                WelcomeLoopClientPhone(time: time, sample: sample, scale: scale)
            }
            piece(.camera, Places.camera, anchor: .topLeading) {
                WelcomeLoopCamera(time: time, sample: sample, scale: scale)
            }
            compare
            piece(.chat, Places.chat, anchor: .topLeading) { WelcomeLoopChat(time: time, sample: sample, scale: scale) }
            WelcomeLoopGhosts(time: time, sample: sample, scale: scale)
            finger
        }
        .frame(width: scale(Places.width), height: scale(Places.height), alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    /// Where the conversation hides what is under it: while it is open at rest (in place, full size, opaque), the
    /// record's rows below it are left out, so the stage draws only what shows.
    private var chatCover: CGRect? {
        let chat = WelcomeLoopTracks.frame(.chat, at: time)
        let isAtRest = chat.opacity > 0.999 && abs(chat.dx) < 0.001 && abs(chat.dy) < 0.001
            && abs(chat.scaleX - 1) < 0.001 && abs(chat.scaleY - 1) < 0.001
        return isAtRest ? Places.chat : nil
    }

    /// The card the agenda and the record share: it grows with the record and its light crosses it once complete.
    private var card: some View {
        let height = CGFloat(WelcomeLoopTracks.frame(.cardHeight, at: time).length)
        let shape = RoundedRectangle(cornerRadius: scale(Radius.card), style: .continuous)
        let sheen = WelcomeLoopTracks.frame(.sheen, at: time)
        return shape
            .fill(Palette.surface)
            .overlay {
                if sheen.isShown {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.2), .init(color: WelcomeLoopPalette.sheen, location: 0.5),
                            .init(color: .clear, location: 0.8)
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )
                    .frame(width: scale(120))
                    .rotationEffect(.degrees(15))
                    .offset(x: sheenLeading(sheen.dx))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .opacity(sheen.opacity)
                    .clipShape(shape)
                    .environment(\.layoutDirection, .leftToRight)
                }
            }
            .overlay(shape.strokeBorder(Palette.hairline, lineWidth: 1))
            .shadow(color: WelcomeLoopPalette.cardShadow, radius: scale(12), y: scale(8))
            .loopPiece(CGRect(x: 0, y: Places.cardTop, width: Places.width, height: max(height, 1)), scale: scale)
    }

    /// The sheen's left edge: it crosses from the leading side.
    private func sheenLeading(_ travel: Double) -> CGFloat {
        let left = scale.points(travel)
        return scale.isRightToLeft ? scale(Places.width - 120) - left : left
    }

    @ViewBuilder
    private var seal: some View {
        let mark = WelcomeLoopTracks.frame(.seal, at: time)
        let ring = WelcomeLoopTracks.frame(.sealRing, at: time)
        if ring.isShown {
            RoundedRectangle(cornerRadius: scale(11), style: .continuous)
                .stroke(BrandPalette.tile, lineWidth: scale(2))
                .loopPiece(Places.seal, ring, scale: scale)
        }
        if mark.isShown { BrandMark(size: scale(Places.seal.width)).loopPiece(Places.seal, mark, scale: scale) }
    }

    @ViewBuilder
    private var compare: some View {
        let frame = WelcomeLoopTracks.frame(.compare, at: time)
        if frame.isShown {
            let divider = WelcomeLoopTracks.frame(.divider, at: time)
            let labels = WelcomeLoopTracks.frame(.compareLabels, at: time)
            WelcomeLoopCompare(
                position: divider.dx, lineScale: divider.scaleY, labelsOpacity: labels.opacity, sample: sample,
                scale: scale
            )
            .clipShape(RoundedRectangle(cornerRadius: scale(22), style: .continuous))
            .loopPiece(Places.camera, frame, anchor: .topLeading, scale: scale)
        }
    }

    @ViewBuilder
    private var finger: some View {
        let frame = WelcomeLoopTracks.frame(.finger, at: time)
        if frame.isShown {
            let side = Places.fingerSize
            Circle()
                .fill(WelcomeLoopPalette.touch)
                .overlay(Circle().stroke(WelcomeLoopPalette.touchRing, lineWidth: scale(2)))
                .loopPiece(CGRect(x: -side / 2, y: -side / 2, width: side, height: side), frame, scale: scale)
        }
    }

    @ViewBuilder
    private func piece(
        _ part: WelcomeLoopPart, _ rect: CGRect, anchor: UnitPoint, @ViewBuilder content: () -> some View
    ) -> some View {
        let frame = WelcomeLoopTracks.frame(part, at: time)
        if frame.isShown { content().loopPiece(rect, frame, anchor: anchor, scale: scale) }
    }
}
