//
//  WelcomeLoopChat.swift
//  BelloHub
//

import SwiftUI

/// The client's WhatsApp conversation that the follow-up button opens in the welcome loop (FC-67): her last message,
/// and the professional's follow-up already written in the field; one tap on send and it goes, "Sent by you".
struct WelcomeLoopChat: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    var body: some View {
        VStack(spacing: 0) {
            header
            messages
            composer
        }
        .background(WelcomeLoopPalette.chatWall)
        .clipShape(RoundedRectangle(cornerRadius: scale(Radius.card), style: .continuous))
    }

    private var header: some View {
        HStack(spacing: scale(10)) {
            Avatar(name: sample.client, id: sample.client, size: scale(32))
            VStack(alignment: .leading, spacing: 0) {
                Text(sample.client).font(WelcomeLoopTypography.sans(scale(15), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                Text(verbatim: "WhatsApp").font(WelcomeLoopTypography.sans(scale(12))).foregroundStyle(Palette.ink2)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, scale(14))
        .padding(.vertical, scale(10))
        .background(Palette.surface)
    }

    private var messages: some View {
        let sent = WelcomeLoopTracks.frame(.sentBubble, at: time)
        return ZStack(alignment: .top) {
            Text(sample.today)
                .font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
                .foregroundStyle(Palette.ink2)
                .padding(.horizontal, scale(10))
                .padding(.vertical, scale(5))
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: scale(10), style: .continuous))
                .padding(.top, scale(10))
            bubble(sample.clientMessage, isMine: false)
                .padding(.top, scale(34))
                .frame(maxWidth: .infinity, alignment: .leading)
            if sent.isShown {
                VStack(alignment: .trailing, spacing: scale(3)) {
                    Text(sample.followUpMessage)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: scale(4)) {
                        Image(icon: .check).font(WelcomeLoopTypography.sans(scale(10), weight: .bold))
                        Text(sample.sentByYou).font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
                    }
                    .foregroundStyle(Palette.sageText)
                }
                .modifier(WelcomeLoopBubble(isMine: true, scale: scale))
                .frame(width: scale(WelcomeLoopGeometry.width * 0.78))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.bottom, scale(8))
                .loopMoved(sent, scale: scale)
            }
        }
        .padding(.horizontal, scale(12))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func bubble(_ text: String, isMine: Bool) -> some View {
        Text(text)
            .modifier(WelcomeLoopBubble(isMine: isMine, scale: scale))
            .frame(maxWidth: scale(WelcomeLoopGeometry.width * 0.7), alignment: .leading)
    }

    private var composer: some View {
        let full = WelcomeLoopTracks.frame(.composerFull, at: time)
        let empty = WelcomeLoopTracks.frame(.composerEmpty, at: time)
        return HStack(alignment: .bottom, spacing: scale(8)) {
            ZStack(alignment: .bottomLeading) {
                if empty.isShown {
                    field(sample.messageField, color: Palette.ink2).frame(height: scale(40)).opacity(empty.opacity)
                }
                if full.isShown { field(sample.followUpMessage, color: Palette.ink).opacity(full.opacity) }
            }
            WelcomeLoopSendButton(scale: scale)
                .scaleEffect(WelcomeLoopTracks.frame(.sendButton, at: time).scaleX)
        }
        .padding(.horizontal, scale(10))
        .padding(.bottom, scale(9))
        .frame(height: scale(WelcomeLoopGeometry.composerHeight), alignment: .bottom)
    }

    private func field(_ text: String, color: Color) -> some View {
        Text(text)
            .font(WelcomeLoopTypography.sans(scale(14)))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, scale(13))
            .padding(.vertical, scale(9))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: scale(20), style: .continuous))
    }
}
