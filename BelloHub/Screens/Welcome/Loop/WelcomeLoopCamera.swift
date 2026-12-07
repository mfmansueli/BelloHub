//
//  WelcomeLoopCamera.swift
//  BelloHub
//

import SwiftUI

/// The camera the client's phone becomes in the welcome loop (FT-06): the after picture, with the before shown faintly
/// over it until the two line up ("Lined up with the before photo"), then a tap on the shutter and a soft flash. The
/// camera's own controls are drawn as the real camera draws them, in its dark surround.
struct WelcomeLoopCamera: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale
    @Environment(\.motionPolicy) private var policy

    var body: some View {
        let live = WelcomeLoopTracks.frame(.cameraLive, at: time)
        let before = WelcomeLoopTracks.frame(.cameraBefore, at: time)
        ZStack(alignment: .top) {
            WelcomeLoopSkin(kind: .after)
                .scaleEffect(1.08)
                .loopMoved(live, scale: scale)
            if before.isShown { WelcomeLoopSkin(kind: .before).opacity(before.opacity) }
            thirds
            topBar
            line
            bottomBar
            let flash = WelcomeLoopTracks.frame(.flash, at: time)
            if flash.isShown, policy.allowsFlash { WelcomeLoopPalette.flash.opacity(flash.opacity) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CameraPalette.surround)
        .clipShape(RoundedRectangle(cornerRadius: scale(22), style: .continuous))
    }

    private var thirds: some View {
        HStack(spacing: 0) {
            Color.clear
            WelcomeLoopPalette.cameraGuide.frame(width: 1)
            Color.clear
            WelcomeLoopPalette.cameraGuide.frame(width: 1)
            Color.clear
        }
    }

    private var topBar: some View {
        HStack {
            round(.close)
            Spacer()
            HStack(spacing: scale(4)) {
                Text(sample.after).font(WelcomeLoopTypography.sans(scale(14), weight: .semibold)).lineLimit(1)
                Image(icon: .chevronDown).font(WelcomeLoopTypography.sans(scale(10), weight: .bold))
            }
            .foregroundStyle(PhotoOverlayPalette.ink)
            .padding(.horizontal, scale(12))
            .frame(height: scale(30))
            .background(WelcomeLoopPalette.cameraPill, in: Capsule())
            .overlay(Capsule().strokeBorder(WelcomeLoopPalette.cameraPillEdge, lineWidth: 1))
            Spacer()
            round(.bolt)
        }
        .padding(.horizontal, scale(10))
        .frame(height: scale(46))
        .background(WelcomeLoopPalette.cameraBar)
        .loopMoved(WelcomeLoopTracks.frame(.cameraTop, at: time), scale: scale)
    }

    @ViewBuilder
    private var line: some View {
        let frame = WelcomeLoopTracks.frame(.cameraLine, at: time)
        if frame.isShown {
            HStack(spacing: scale(5)) {
                Image(icon: .lock).font(WelcomeLoopTypography.sans(scale(10), weight: .semibold))
                Text(sample.linedUp).font(WelcomeLoopTypography.sans(scale(11), weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .foregroundStyle(PhotoOverlayPalette.ink)
            .padding(.horizontal, scale(9))
            .frame(height: scale(22))
            .background(WelcomeLoopPalette.cameraLine, in: Capsule())
            .padding(.top, scale(52))
            .padding(.horizontal, scale(10))
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(frame.opacity)
        }
    }

    private var bottomBar: some View {
        ZStack {
            WelcomeLoopSkin(kind: .before)
                .frame(width: scale(40), height: scale(40))
                .clipShape(RoundedRectangle(cornerRadius: scale(9), style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: scale(9), style: .continuous)
                        .strokeBorder(PhotoOverlayPalette.ink, lineWidth: scale(2))
                )
                .padding(.leading, scale(16))
                .frame(maxWidth: .infinity, alignment: .leading)
            Circle()
                .fill(Palette.action)
                .padding(scale(6))
                .overlay(Circle().strokeBorder(PhotoOverlayPalette.ink, lineWidth: scale(3)))
                .frame(width: scale(52), height: scale(52))
                .scaleEffect(WelcomeLoopTracks.frame(.shutter, at: time).scaleX)
        }
        .frame(height: scale(70))
        .background(WelcomeLoopPalette.cameraBottom)
        .loopMoved(WelcomeLoopTracks.frame(.cameraBottom, at: time), scale: scale)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }

    private func round(_ icon: Icon) -> some View {
        Image(icon: icon)
            .font(WelcomeLoopTypography.sans(scale(13), weight: .semibold))
            .foregroundStyle(PhotoOverlayPalette.ink)
            .frame(width: scale(30), height: scale(30))
            .background(WelcomeLoopPalette.cameraButton, in: Circle())
    }
}
