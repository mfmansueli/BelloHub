//
//  WelcomeLoopCaptionMotion.swift
//  BelloHub
//

import Foundation

/// How the welcome loop's captions come and go (canvas boas-vindas-v2): each comes in a moment before its beat, its
/// icon pops (`soft`) and its words rise one after another; it leaves upwards just before the next one. The first
/// caption comes back over the loop's last half second, so the round closes on it. With Reduce Motion a caption only
/// fades (`still` tracks). Pure, so the timings are tested.
enum WelcomeLoopCaptionMotion {
    typealias Key = WelcomeLoopKey

    /// When the first caption comes back, over the record folding into the agenda.
    static let firstReturn = 14.45
    /// The first caption's words rise again from here.
    private static let firstWordsReturn = 14.5
    /// How long a word takes to rise, and the gap between two words.
    private static let wordRise = 0.5
    private static let wordStagger = 0.04
    private static let leave = 0.2

    /// A caption's tracks, built once: the screen reads them every frame.
    struct Tracks: Sendable {
        let caption: WelcomeLoopTrack
        let tile: WelcomeLoopTrack
        let words: [WelcomeLoopTrack]

        /// Word `index`'s track; a caption longer than the cache builds its own.
        func word(_ index: Int, of beat: WelcomeLoopBeat) -> WelcomeLoopTrack {
            words.indices.contains(index) ? words[index] : WelcomeLoopCaptionMotion.word(index, of: beat)
        }
    }

    static let tracks: [WelcomeLoopBeat: Tracks] = Dictionary(
        uniqueKeysWithValues: WelcomeLoopBeat.allCases.map { beat in
            (beat, Tracks(caption: caption(beat), tile: tile(beat), words: (0..<16).map { word($0, of: beat) }))
        }
    )

    /// When `beat`'s caption arrives (the first one is on screen when the loop starts).
    static func arrival(of beat: WelcomeLoopBeat) -> Double {
        beat == .booking ? 0 : beat.start - 0.05
    }

    /// When `beat`'s caption starts to leave.
    static func departure(of beat: WelcomeLoopBeat) -> Double {
        beat == .record ? 14.3 : beat.end - 0.15
    }

    /// The caption as a whole: its opacity and a small lift as it leaves.
    static func caption(_ beat: WelcomeLoopBeat) -> WelcomeLoopTrack {
        let out = departure(of: beat)
        guard beat != .booking else {
            return WelcomeLoopTrack([
                .at(0, dy: 0, op: 1), .at(out, dy: 0, op: 1), .at(out + leave, dy: -8, op: 0),
                .at(firstReturn, dy: -8, op: 0), .at(firstReturn + 0.01, dy: 0, op: 1), .at(15, dy: 0, op: 1)
            ])
        }
        let arrival = arrival(of: beat)
        return WelcomeLoopTrack([
            .at(0, dy: -8, op: 0), .at(arrival - 0.02, dy: -8, op: 0), .at(arrival - 0.01, dy: 0, op: 0),
            .at(arrival, dy: 0, op: 1), .at(out, dy: 0, op: 1), .at(out + leave, .accelerate, dy: -8, op: 0),
            .at(15, dy: -8, op: 0)
        ])
    }

    /// The caption's icon tile: it pops in with the soft overshoot.
    static func tile(_ beat: WelcomeLoopBeat) -> WelcomeLoopTrack {
        let out = departure(of: beat)
        guard beat != .booking else {
            return WelcomeLoopTrack([
                .at(0, sc: 1, op: 1), .at(14.4, sc: 1, op: 1), .at(14.41, sc: 0.7, op: 0), .at(14.5, sc: 0.7, op: 0),
                .at(14.9, .soft, sc: 1, op: 1)
            ])
        }
        let arrival = arrival(of: beat)
        return WelcomeLoopTrack([
            .at(0, sc: 0.7, op: 0), .at(arrival, sc: 0.7, op: 0), .at(arrival + 0.45, .soft, sc: 1, op: 1),
            .at(out + leave, sc: 1, op: 1), .at(out + leave + 0.01, sc: 0.7, op: 0), .at(15, sc: 0.7, op: 0)
        ])
    }

    /// Word `index` of the caption: it rises 14 points into place.
    static func word(_ index: Int, of beat: WelcomeLoopBeat) -> WelcomeLoopTrack {
        let out = departure(of: beat)
        guard beat != .booking else {
            // A long caption's last words still land before the loop ends.
            let start = min(firstWordsReturn + 0.06 + Double(index) * wordStagger, 14.95)
            let rise = min(wordRise, 15 - start)
            return WelcomeLoopTrack([
                .at(0, dy: 0, op: 1), .at(14.4, dy: 0, op: 1), .at(14.41, dy: 14, op: 0), .at(start, dy: 14, op: 0),
                .at(start + rise, dy: 0, op: 1)
            ])
        }
        let start = arrival(of: beat) + 0.06 + Double(index) * wordStagger
        return WelcomeLoopTrack([
            .at(0, dy: 14, op: 0), .at(start, dy: 14, op: 0), .at(start + wordRise, dy: 0, op: 1),
            .at(out + leave, dy: 0, op: 1), .at(out + leave + 0.01, dy: 14, op: 0), .at(15, dy: 14, op: 0)
        ])
    }

    /// With Reduce Motion: the caption of the still on screen, and nothing else.
    static func stillOpacity(of beat: WelcomeLoopBeat, at time: Double) -> Double {
        WelcomeLoopSchedule.stillBeat(at: time) == beat ? 1 : 0
    }
}
