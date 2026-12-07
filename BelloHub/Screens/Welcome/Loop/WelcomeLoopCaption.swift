//
//  WelcomeLoopCaption.swift
//  BelloHub
//

import SwiftUI

/// The words of the welcome loop under its stage (D194): the beat's caption, its words rising one after another with
/// the action, and its icon in the beat's area color (the last one is the Bello Hub mark). All six are laid in the same
/// place, so the row keeps the height of the longest and nothing under it moves; at large text sizes they wrap. With
/// Reduce Motion the caption of the still on screen just shows.
struct WelcomeLoopCaption: View {
    let viewModel: WelcomeLoopViewModel
    let mode: WelcomeLoopMode
    @Environment(\.locale) private var locale
    @ScaledMetric(relativeTo: .title3) private var tile: CGFloat = 32

    var body: some View {
        TimelineView(schedule) { context in
            let time = viewModel.time(at: context.date)
            ZStack(alignment: .topLeading) {
                ForEach(WelcomeLoopBeat.allCases, id: \.self) { beat in
                    caption(beat, time: time)
                }
            }
            .animation(
                mode == .stills ? .easeInOut(duration: Motion.Duration.reducedFade) : nil,
                value: WelcomeLoopSchedule.stillBeat(at: time)
            )
        }
    }

    private var schedule: AnimationTimelineSchedule {
        .animation(
            minimumInterval: mode == .moving ? WelcomeLoopSchedule.frameInterval : WelcomeLoopSchedule.stillCheck,
            paused: !viewModel.isPlaying
        )
    }

    private func caption(_ beat: WelcomeLoopBeat, time: Double) -> some View {
        let words = beat.caption.resolved(in: locale).split(separator: " ").map(String.init)
        let whole = frame(WelcomeLoopCaptionMotion.caption(beat), time: time, beat: beat)
        let icon = frame(WelcomeLoopCaptionMotion.tile(beat), time: time, beat: beat)
        return HStack(alignment: .top, spacing: Spacing.row) {
            badge(beat)
                .scaleEffect(icon.scaleX)
                .opacity(icon.opacity)
            FlowLayout(spacing: Spacing.xs, lineSpacing: 0) {
                ForEach(words.indices, id: \.self) { index in
                    let word = frame(WelcomeLoopCaptionMotion.word(index, of: beat), time: time, beat: beat)
                    Text(verbatim: words[index])
                        .offset(y: word.dy)
                        .opacity(word.opacity)
                }
            }
            .font(Typography.emphasis)
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .offset(y: whole.dy)
        .opacity(whole.opacity)
    }

    /// Moving, a piece's track at `time`; still, only the still's caption, all in place.
    private func frame(_ track: WelcomeLoopTrack, time: Double, beat: WelcomeLoopBeat) -> WelcomeLoopFrame {
        switch mode {
        case .moving: track.frame(at: time)
        case .stills: WelcomeLoopFrame(opacity: WelcomeLoopCaptionMotion.stillOpacity(of: beat, at: time))
        }
    }

    @ViewBuilder
    private func badge(_ beat: WelcomeLoopBeat) -> some View {
        if let area = beat.area, let icon = beat.icon {
            IconTile(icon: icon, area: area, side: tile)
        } else {
            BrandMark(size: tile)
        }
    }
}
