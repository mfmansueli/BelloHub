//
//  WelcomeLoopCaption.swift
//  BelloHub
//

import SwiftUI

/// The words of the welcome loop under its stage (D194): the beat's caption, its words rising one after another with
/// the action, and its icon in the beat's area color (the last one is the Bello Hub mark). Only the captions on screen
/// are drawn (two while one leaves and the next comes); the row keeps two lines' height, so nothing under it moves
/// while the captions change. At the accessibility sizes the icon goes above the words, which keep the whole width.
/// With Reduce Motion the caption of the still on screen just shows.
struct WelcomeLoopCaption: View {
    let viewModel: WelcomeLoopViewModel
    let mode: WelcomeLoopMode
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var tile: CGFloat = 32
    /// Two lines of the caption, the height the row keeps.
    @ScaledMetric(relativeTo: .title3) private var twoLines: CGFloat = 52

    var body: some View {
        TimelineView(schedule) { context in
            let time = viewModel.time(at: context.date)
            ZStack(alignment: .topLeading) {
                ForEach(shown(at: time), id: \.self) { beat in
                    caption(beat, time: time)
                }
            }
            .frame(minHeight: twoLines, alignment: .topLeading)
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

    /// The captions with something on screen at `time`.
    private func shown(at time: Double) -> [WelcomeLoopBeat] {
        switch mode {
        case .moving: WelcomeLoopBeat.allCases.filter { tracks($0).caption.frame(at: time).isShown }
        case .stills: [WelcomeLoopSchedule.stillBeat(at: time)]
        }
    }

    private func caption(_ beat: WelcomeLoopBeat, time: Double) -> some View {
        let words = beat.caption.resolved(in: locale).split(separator: " ").map(String.init)
        let tracks = tracks(beat)
        let whole = frame(tracks.caption, time: time, beat: beat)
        let icon = frame(tracks.tile, time: time, beat: beat)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
        return layout {
            badge(beat)
                .scaleEffect(icon.scaleX)
                .opacity(icon.opacity)
            FlowLayout(spacing: Spacing.xs, lineSpacing: 0) {
                ForEach(words.indices, id: \.self) { index in
                    let word = frame(tracks.word(index, of: beat), time: time, beat: beat)
                    Text(verbatim: words[index])
                        // A word longer than the whole width (a long compound) shrinks rather than breaks.
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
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

    private func tracks(_ beat: WelcomeLoopBeat) -> WelcomeLoopCaptionMotion.Tracks {
        WelcomeLoopCaptionMotion.tracks[beat] ?? WelcomeLoopCaptionMotion.Tracks(
            caption: WelcomeLoopCaptionMotion.caption(beat), tile: WelcomeLoopCaptionMotion.tile(beat), words: []
        )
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
