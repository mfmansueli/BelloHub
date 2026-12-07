//
//  WelcomeLoopStage.swift
//  BelloHub
//

import SwiftUI

/// The welcome loop's stage at the size the column gives it (D194): moving, one frame a display refresh while the clock
/// plays; or, when nothing may move, the still of the beat on screen, changing with a short crossfade. It stops drawing
/// new frames while paused. Fades out at its bottom edge into the page. Hidden from VoiceOver: the caption row carries
/// the loop's summary.
struct WelcomeLoopStage: View {
    let viewModel: WelcomeLoopViewModel
    let mode: WelcomeLoopMode
    @Environment(\.locale) private var locale
    @Environment(\.layoutDirection) private var layoutDirection

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        GeometryReader { proxy in
            let unit = min(proxy.size.width / Places.width, proxy.size.height / Places.height)
            let scale = WelcomeLoopScale(unit: unit, isRightToLeft: layoutDirection == .rightToLeft)
            let sample = WelcomeLoopSample(locale: locale)
            TimelineView(schedule) { context in
                frame(time: viewModel.time(at: context.date), sample: sample, scale: scale)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .black, location: Places.fadeStart / Places.height),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
        #if DEBUG
        .overlay(alignment: .topLeading) { if LaunchOptions.current.appearance.marksWelcomeLoop { marker } }
        #endif
    }

    private var schedule: AnimationTimelineSchedule {
        .animation(
            minimumInterval: mode == .moving ? WelcomeLoopSchedule.frameInterval : WelcomeLoopSchedule.stillCheck,
            paused: !viewModel.isPlaying
        )
    }

    @ViewBuilder
    private func frame(time: Double, sample: WelcomeLoopSample, scale: WelcomeLoopScale) -> some View {
        switch mode {
        case .moving:
            WelcomeLoopScene(time: time, sample: sample, scale: scale)
        case .stills:
            let still = WelcomeLoopSchedule.stillBeat(at: time)
            ZStack {
                ForEach([still], id: \.self) { beat in
                    WelcomeLoopScene(time: beat.keyMoment, sample: sample, scale: scale)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: Motion.Duration.reducedFade), value: still)
        }
    }

    #if DEBUG
    /// `-uiMarkWelcomeLoop`: what the loop does, for `WelcomeLoopUITests`. Only with the launch argument, so the
    /// accessibility audits never meet it.
    private var marker: some View {
        TimelineView(.periodic(from: .now, by: WelcomeLoopSchedule.stillCheck)) { context in
            let time = viewModel.time(at: context.date)
            let playing = viewModel.isPlaying ? "playing" : "paused"
            let moment = mode == .moving ? time : WelcomeLoopSchedule.stillBeat(at: time).keyMoment
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityLabel(Text(verbatim: "\(mode) \(playing) \(String(format: "%.1f", moment))"))
                .accessibilityIdentifier("welcome.loop.state")
        }
    }
    #endif
}
