//
//  WelcomeLoopTracks.swift
//  BelloHub
//

import CoreGraphics

/// The welcome loop's timeline: one track per piece (`WelcomeLoopPart`), the canvas's keyframes (boas-vindas-v2,
/// "Como foi feito") with its places taken from `WelcomeLoopGeometry`. A piece that becomes another (the time that
/// lands in the agenda, the agenda row that becomes the record, her phone that becomes the camera, the button that
/// opens the conversation) starts where the other is and lands where it goes: the moves are the difference of the two
/// places. Every track ends where it started (`WelcomeLoopTracksTests`), so the loop has no cut.
enum WelcomeLoopTracks {
    typealias Key = WelcomeLoopKey
    private typealias Geometry = WelcomeLoopGeometry

    /// Every track, built once.
    static let all: [WelcomeLoopPart: WelcomeLoopTrack] = {
        var tracks: [WelcomeLoopPart: WelcomeLoopTrack] = [:]
        for part in WelcomeLoopPart.allCases { tracks[part] = WelcomeLoopTrack(keys(for: part)) }
        return tracks
    }()

    /// Where `part` is at `time`.
    static func frame(_ part: WelcomeLoopPart, at time: Double) -> WelcomeLoopFrame {
        all[part]?.frame(at: time) ?? WelcomeLoopFrame()
    }

    // MARK: - Keyframes

    // One case per piece: a table of keyframes rather than branching logic, kept in one switch so the compiler checks
    // that every piece has its track.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    static func keys(for part: WelcomeLoopPart) -> [Key] {
        switch part {
        case .cardHeight: cardHeight
        case .agendaRest:
            [.at(0, dy: 0, op: 1), .at(2.4, dy: 0, op: 1), .at(2.6, dy: -6, op: 0), .at(14.7, dy: 6, op: 0),
             .at(15, dy: 0, op: 1)]
        case .freeBox: [.at(0, op: 1), .at(1.0, op: 1), .at(1.15, op: 0), .at(14.7, op: 0), .at(15, op: 1)]
        case .bookedWash: [.at(0, op: 0), .at(1.0, op: 0), .at(1.2, op: 1), .at(2.4, op: 1), .at(2.6, op: 0)]
        case .bookedRow: bookedRow
        case .slotChosen:
            [.at(0, op: 0), .at(0.36, op: 0), .at(0.46, op: 1), .at(7.9, op: 1), .at(7.91, op: 0), .at(15, op: 0)]
        case .slotGhost: slotGhost
        case .slotGhostLift: slotGhostLift
        case .recordHeader: recordHeader
        case .rememberLabel:
            [.at(0, op: 0), .at(3.55, op: 0), .at(3.85, op: 1), .at(14.5, op: 1), .at(14.7, op: 0)]
        case .allergyFlag:
            [.at(0, sc: 0.85, op: 0), .at(3.78, sc: 0.85, op: 0), .at(3.86, op: 1), .at(4.2, .soft, sc: 1),
             .at(14.5, sc: 1, op: 1), .at(14.7, op: 0), .at(14.71, sc: 0.85)]
        case .allergyRing:
            [.at(0, sc: 1, op: 0), .at(3.85, sc: 1, op: 0), .at(3.9, op: 0.7), .at(4.7, sc: 1.25, op: 0),
             .at(4.71, sc: 1)]
        case .documentRow:
            [.at(0, dy: 8, op: 0), .at(6.6, dy: 8, op: 0), .at(6.95, dy: 0, op: 1), .at(14.5, dy: 0, op: 1),
             .at(14.7, op: 0),
             .at(14.71, dy: 8)]
        case .photoRow: photoRow
        case .followUpRow:
            [.at(0, dy: 10, op: 0), .at(10.55, dy: 10, op: 0), .at(10.85, dy: 0, op: 1), .at(14.5, dy: 0, op: 1),
             .at(14.7, op: 0), .at(14.71, dy: 10)]
        case .followUpButton: [.at(0, sc: 1), .at(10.93, sc: 1), .at(10.99, sc: 0.86), .at(11.15, sc: 1)]
        case .followUpReady: [.at(0, op: 1), .at(13.0, op: 1), .at(13.12, op: 0), .at(14.7, op: 0), .at(14.71, op: 1)]
        case .followUpSent: [.at(0, op: 0), .at(13.08, op: 0), .at(13.3, op: 1), .at(14.7, op: 1), .at(14.71, op: 0)]
        case .seal:
            [.at(0, sc: 0.45, op: 0), .at(13.4, sc: 0.45, op: 0), .at(13.55, op: 1), .at(13.78, .soft, sc: 1.09),
             .at(14.0, sc: 1), .at(14.5, sc: 1, op: 1), .at(14.65, op: 0), .at(14.66, sc: 0.45)]
        case .sealRing:
            [.at(0, sc: 0.9, op: 0), .at(13.55, sc: 0.9, op: 0), .at(13.6, op: 0.55), .at(14.6, sc: 1.7, op: 0),
             .at(14.61, sc: 0.9)]
        case .sheen:
            [.at(0, dx: -140, op: 0), .at(13.55, dx: -140, op: 0), .at(13.56, op: 1),
             .at(14.35, .sweep, dx: 380, op: 1),
             .at(14.36, op: 0), .at(14.37, dx: -140)]
        case .clientPhone: clientPhone
        case .bookingPage:
            [.at(0, dx: 0, op: 1), .at(2.45, dx: 0, op: 1), .at(2.9, dx: -70, op: 0.4), .at(7.95, dx: -70, op: 0.4),
             .at(7.96, dx: 0, op: 1)]
        case .questionPage: questionPage
        case .consentPage: consentPage
        case .latexHighlight: [.at(0, op: 0), .at(3.2, op: 0), .at(3.3, op: 1), .at(7.95, op: 1), .at(7.96, op: 0)]
        case .latexCheck:
            [.at(0, sc: 0.4, op: 0), .at(3.2, sc: 0.4, op: 0), .at(3.5, .soft, sc: 1, op: 1), .at(7.95, sc: 1, op: 1),
             .at(7.96, sc: 0.4, op: 0)]
        case .latexGhost: latexGhost
        case .latexGhostLift: latexGhostLift
        case .signatureInk: signatureInk
        case .signatureGhost: signatureGhost
        case .signatureGhostShrink: signatureGhostShrink
        case .camera: camera
        case .cameraLive:
            [.at(0, dx: 14, dy: 8, rot: 2.5), .at(7.9, dx: 14, dy: 8, rot: 2.5), .at(8.15, dx: 0, dy: 0, rot: 0),
             .at(8.7, dx: 0, dy: 0, rot: 0), .at(8.71, dx: 14, dy: 8, rot: 2.5)]
        case .cameraBefore: [.at(0, op: 0.42), .at(8.2, op: 0.42), .at(8.3, op: 0), .at(8.7, op: 0),
                             .at(8.71, op: 0.42)]
        case .cameraTop:
            [.at(0, dy: 0, op: 1), .at(8.35, dy: 0, op: 1), .at(8.62, dy: -50, op: 0), .at(8.7, dy: -50, op: 0),
             .at(8.71, dy: 0, op: 1)]
        case .cameraBottom:
            [.at(0, dy: 0, op: 1), .at(8.35, dy: 0, op: 1), .at(8.62, dy: 74, op: 0), .at(8.7, dy: 74, op: 0),
             .at(8.71, dy: 0, op: 1)]
        case .cameraLine: [.at(0, op: 0), .at(7.95, op: 0), .at(8.12, op: 1), .at(8.3, op: 1), .at(8.42, op: 0)]
        case .shutter: [.at(0, sc: 1), .at(8.18, sc: 1), .at(8.24, sc: 0.86), .at(8.4, sc: 1)]
        case .flash: [.at(0, op: 0), .at(8.22, op: 0), .at(8.25, .linear, op: 0.2), .at(8.37, .linear, op: 0)]
        case .compare: compare
        case .divider: divider
        case .compareLabels: [.at(0, op: 0), .at(8.6, op: 0), .at(8.8, op: 1), .at(10.6, op: 1), .at(10.61, op: 0)]
        case .chat: chat
        case .composerFull: [.at(0, op: 1), .at(11.72, op: 1), .at(11.8, op: 0), .at(13.35, op: 0), .at(13.36, op: 1)]
        case .composerEmpty: [.at(0, op: 0), .at(11.74, op: 0), .at(11.86, op: 1), .at(13.35, op: 1), .at(13.36, op: 0)]
        case .sendButton: [.at(0, sc: 1), .at(11.68, sc: 1), .at(11.74, sc: 0.86), .at(11.9, sc: 1)]
        case .sentBubble: sentBubble
        case .finger: WelcomeLoopFingerPath.keys
        }
    }
}
