//
//  WelcomeLoopClientPhone.swift
//  BelloHub
//

import SwiftUI

/// The client's phone in the welcome loop: her booking page, then the health form, then the consent, each sliding in
/// over the one before. It rises for the signature and becomes the camera (`WelcomeLoopCamera`).
struct WelcomeLoopClientPhone: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        let screen = RoundedRectangle(cornerRadius: scale(31), style: .continuous)
        ZStack(alignment: .top) {
            page(.bookingPage) { WelcomeLoopBookingPage(time: time, sample: sample, scale: scale) }
            page(.questionPage) { WelcomeLoopQuestionPage(time: time, sample: sample, scale: scale) }
            page(.consentPage) { WelcomeLoopConsentPage(time: time, sample: sample, scale: scale) }
            Capsule()
                .fill(WelcomeLoopPalette.island)
                .frame(width: scale(62), height: scale(18))
                .padding(.top, scale(8))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg)
        .clipShape(screen)
        .padding(scale(Places.phoneBezel))
        .background(WelcomeLoopPalette.phoneBody, in: RoundedRectangle(cornerRadius: scale(36), style: .continuous))
        .shadow(color: WelcomeLoopPalette.phoneShadow, radius: scale(20), y: scale(20))
    }

    @ViewBuilder
    private func page(_ part: WelcomeLoopPart, @ViewBuilder content: () -> some View) -> some View {
        let frame = WelcomeLoopTracks.frame(part, at: time)
        if frame.isShown, abs(frame.dx) < Double(Places.phoneScreen.width) {
            content()
                .padding(.top, scale(Places.pageTop))
                .padding(.horizontal, scale(Places.pageSide))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Palette.bg)
                .loopMoved(frame, scale: scale)
        }
    }
}
