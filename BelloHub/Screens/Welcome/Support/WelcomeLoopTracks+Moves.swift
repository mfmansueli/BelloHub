//
//  WelcomeLoopTracks+Moves.swift
//  BelloHub
//

import CoreGraphics

/// The tracks of the pieces that travel from one place to another: each starts where the piece it becomes is (or
/// lands where it goes), measured on `WelcomeLoopGeometry`.
extension WelcomeLoopTracks {
    private typealias Places = WelcomeLoopGeometry

    /// The card grows from the agenda into the record, one row a beat, and folds back into the agenda.
    static var cardHeight: [Key] {
        let agenda = Double(Places.agendaHeight)
        let record = Places.recordHeights.map(Double.init)
        let heights: [(Double, Double)] = [
            (0, agenda), (2.4, agenda), (2.9, record[0]), (3.4, record[0]), (3.85, record[1]), (6.45, record[1]),
            (6.95, record[2]), (10.2, record[2]), (10.58, record[3]), (10.6, record[3]), (10.88, record[4]),
            (14.5, record[4]), (15, agenda)
        ]
        return heights.map { Key.at($0.0, len: $0.1) }
    }

    /// From the booked row of the agenda to the record's first row.
    private static var rowToHeader: (x: Double, y: Double) {
        (
            Double(Places.recordHeaderRect.minX - Places.bookedRow.minX),
            Double(Places.recordHeaderRect.minY - Places.bookedRow.minY)
        )
    }

    static var bookedRow: [Key] {
        let move = rowToHeader
        return [
            .at(0, dx: 0, dy: 0, op: 0), .at(1.0, op: 0), .at(1.2, op: 1), .at(2.4, dx: 0, dy: 0, op: 1),
            .at(2.9, dx: move.x, dy: move.y), .at(2.62, op: 1), .at(2.8, op: 0), .at(3.0, dx: 0, dy: 0, op: 0)
        ]
    }

    static var recordHeader: [Key] {
        let away = (x: -rowToHeader.x, y: -rowToHeader.y)
        return [
            .at(0, dx: away.x, dy: away.y, op: 0), .at(2.4, dx: away.x, dy: away.y, op: 0), .at(2.6, op: 0),
            .at(2.8, op: 1),
            .at(2.9, dx: 0, dy: 0), .at(14.5, dx: 0, dy: 0, op: 1), .at(14.7, op: 0), .at(14.71, dx: away.x, dy: away.y)
        ]
    }

    /// The 10:00 she taps on her page flies to the agenda's free box (across, then up and down with a lift).
    static var slotGhost: [Key] {
        let across = Double(Places.slot.midX - Places.slotGhostCenter.x)
        return [
            .at(0, dx: across, op: 0), .at(0.48, dx: across, op: 0), .at(0.5, op: 1), .at(1.05, .inOut, dx: 0, op: 1),
            .at(1.14, op: 0)
        ]
    }

    static var slotGhostLift: [Key] {
        let down = Double(Places.slot.midY - Places.slotGhostCenter.y)
        let start = Double(Places.slot.width / Places.slotGhostWidth)
        return [
            .at(0, dy: down, sc: start), .at(0.5, dy: down, sc: start), .at(0.62, dy: down - 8, sc: start * 1.12),
            .at(1.05, dy: 0, sc: 1), .at(1.3, dy: 0, sc: 1), .at(1.31, dy: down, sc: start)
        ]
    }

    /// The "Latex" she ticks flies into the record as the allergy flag.
    static var latexGhost: [Key] {
        let across = Double(Places.latexAnswer.x - Places.latexGhostCenter.x)
        return [
            .at(0, dx: across, op: 0), .at(3.3, dx: across, op: 0), .at(3.34, op: 1), .at(3.85, .inOut, dx: 0),
            .at(3.85, op: 1), .at(3.95, op: 0)
        ]
    }

    static var latexGhostLift: [Key] {
        let down = Double(Places.latexAnswer.y - Places.latexGhostCenter.y)
        return [.at(0, dy: down, sc: 1), .at(3.34, dy: down, sc: 1), .at(3.45, dy: down - 10, sc: 1.1),
                .at(3.85, dy: 0, sc: 1)]
    }

    /// The ink of the signature, revealed from its leading edge as the finger draws it (`x` is how much is still
    /// hidden: -194 to 0).
    static var signatureInk: [Key] {
        let hidden = -Double(WelcomeLoopSignature.size.width)
        return [
            .at(0, dx: hidden, op: 1), .at(5.5, dx: hidden, op: 1), .at(6.25, .linear, dx: 0), .at(6.32, op: 1),
            .at(6.33, op: 0), .at(7.95, dx: 0, op: 0), .at(7.96, dx: hidden, op: 1)
        ]
    }

    /// The signature shrinks from the pad into Documents' small copy.
    static var signatureGhost: [Key] {
        let across = Double(Places.signatureBox.minX - Places.signatureThumbInk.minX)
        return [
            .at(0, dx: across, op: 0), .at(6.32, dx: across, op: 0), .at(6.33, op: 1), .at(6.85, .inOut, dx: 0),
            .at(6.88, op: 1), .at(6.98, op: 0)
        ]
    }

    static var signatureGhostShrink: [Key] {
        let down = Double(Places.signatureBox.minY + Places.phoneRise - Places.signatureThumbInk.minY)
        let width = Double(Places.signatureThumbInk.width / WelcomeLoopSignature.size.width)
        let height = Double(Places.signatureThumbInk.height / WelcomeLoopSignature.size.height)
        return [
            .at(0, dy: down, sx: 1, sy: 1), .at(6.33, dy: down, sx: 1, sy: 1), .at(6.85, dy: 0, sx: width, sy: height),
            .at(7.0, dy: 0, sx: width, sy: height), .at(7.01, dy: down, sx: 1, sy: 1)
        ]
    }

    static var questionPage: [Key] {
        let away = Double(Places.phoneScreen.width)
        return [
            .at(0, dx: away), .at(2.45, dx: away), .at(2.9, dx: 0), .at(4.95, dx: 0), .at(5.4, dx: -70),
            .at(7.95, dx: -70),
            .at(7.96, dx: away)
        ]
    }

    static var consentPage: [Key] {
        let away = Double(Places.phoneScreen.width)
        return [.at(0, dx: away), .at(4.95, dx: away), .at(5.4, dx: 0), .at(7.95, dx: 0), .at(7.96, dx: away)]
    }

    /// Her phone rises for the signature, then becomes the camera (it grows into the camera's place and fades), and
    /// comes back up from below for the next round.
    static var clientPhone: [Key] {
        let rise = Double(Places.phoneRise)
        let toCamera = (
            x: Double(Places.camera.minX - Places.clientPhone.minX),
            y: Double(Places.camera.minY - Places.clientPhone.minY)
        )
        let grow = Double(Places.camera.width / Places.clientPhone.width)
        return [
            .at(0, dx: 0, dy: 0, sc: 1, op: 1), .at(4.95, dy: 0), .at(5.4, dy: rise), .at(6.42, dy: rise),
            .at(6.85, dy: 0),
            .at(7.45, dx: 0, dy: 0, sc: 1, op: 1), .at(7.9, dx: toCamera.x, dy: toCamera.y, sc: grow), .at(7.6, op: 1),
            .at(7.85, op: 0), .at(7.95, dx: 0, dy: 260, sc: 1, op: 0), .at(14.45, dx: 0, dy: 260, sc: 1, op: 0),
            .at(14.46, op: 1), .at(15, dx: 0, dy: 0, sc: 1, op: 1)
        ]
    }

    static var camera: [Key] {
        let from = (
            x: Double(Places.clientPhone.minX - Places.camera.minX),
            y: Double(Places.clientPhone.minY - Places.camera.minY)
        )
        let start = Double(Places.clientPhone.width / Places.camera.width)
        return [
            .at(0, dx: from.x, dy: from.y, sc: start, op: 0), .at(7.45, dx: from.x, dy: from.y, sc: start, op: 0),
            .at(7.65, op: 1), .at(7.9, dx: 0, dy: 0, sc: 1), .at(8.62, op: 1), .at(8.7, op: 0),
            .at(8.71, dx: from.x, dy: from.y, sc: start)
        ]
    }

    /// The big before and after shrinks into the record's photo row.
    private static var compareScale: Double { Double(Places.photoRect.width / Places.camera.width) }

    static var compare: [Key] {
        let scale = compareScale
        let move = (
            x: Double(Places.photoRect.minX - Places.camera.minX),
            y: Double(Places.photoRect.midY - Places.camera.minY) - Double(Places.camera.height) * scale / 2
        )
        return [
            .at(0, dx: 0, dy: 0, sc: 1, op: 0), .at(8.35, op: 0), .at(8.6, op: 1),
            .at(10.2, dx: 0, dy: 0, sc: 1, op: 1),
            .at(10.6, dx: move.x, dy: move.y, sc: scale), .at(10.42, op: 1), .at(10.6, op: 0),
            .at(10.61, dx: 0, dy: 0, sc: 1)
        ]
    }

    static var photoRow: [Key] {
        let scale = compareScale
        let from = (
            x: Double(Places.camera.minX - Places.photoRect.minX),
            y: Double(Places.camera.midY - Places.photoRect.minY) - Double(Places.photoRect.height) / scale / 2
        )
        return [
            .at(0, dx: from.x, dy: from.y, sc: 1 / scale, op: 0),
            .at(10.35, dx: from.x, dy: from.y, sc: 1 / scale, op: 0),
            .at(10.5, op: 1), .at(10.6, dx: 0, dy: 0, sc: 1), .at(14.5, dx: 0, dy: 0, sc: 1, op: 1), .at(14.7, op: 0),
            .at(14.71, dx: from.x, dy: from.y, sc: 1 / scale)
        ]
    }

    /// Where the divider is (`x`, a share of the width) and how much of its line shows (`sy`): it draws itself, rests
    /// in
    /// the middle, sweeps to the before side, across to the after side and back.
    static var divider: [Key] {
        [
            .at(0, dx: 0.5, sy: 0), .at(8.4, dx: 0.5, sy: 0), .at(8.75, sy: 1), .at(9.5, .inOut, dx: 0.5),
            .at(9.75, .inOut, dx: 0.14), .at(10.0, .inOut, dx: 0.86), .at(10.2, .inOut, dx: 0.5),
            .at(10.6, dx: 0.5, sy: 1),
            .at(10.61, sy: 0)
        ]
    }

    /// The follow-up's button opens into the conversation and the conversation folds back into it.
    static var chat: [Key] {
        let button = Places.followUpButton
        let from = (x: Double(button.minX - Places.chat.minX), y: Double(button.minY - Places.chat.minY))
        let width = Double(button.width / Places.chat.width)
        let height = Double(button.height / Places.chat.height)
        return [
            .at(0, dx: from.x, dy: from.y, sx: width, sy: height, op: 0),
            .at(11.0, dx: from.x, dy: from.y, sx: width, sy: height, op: 0), .at(11.12, op: 1),
            .at(11.45, dx: 0, dy: 0, sx: 1, sy: 1), .at(12.9, dx: 0, dy: 0, sx: 1, sy: 1, op: 1),
            .at(13.3, .standard, dx: from.x, dy: from.y, sx: width, sy: height), .at(13.18, op: 1), .at(13.3, op: 0)
        ]
    }

    static var sentBubble: [Key] {
        let rise = Double(Places.sentRise)
        return [
            .at(0, dy: rise, op: 0), .at(11.74, dy: rise, op: 0), .at(11.86, op: 1), .at(12.12, dy: 0),
            .at(13.35, dy: 0, op: 1), .at(13.36, dy: rise, op: 0)
        ]
    }
}
