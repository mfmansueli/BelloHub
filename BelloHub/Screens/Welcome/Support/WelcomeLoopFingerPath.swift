//
//  WelcomeLoopFingerPath.swift
//  BelloHub
//

import CoreGraphics

/// Her finger in the welcome loop: a soft touch that comes in, presses and lifts at each tap (the 10:00 slot, "Latex",
/// the shutter, the follow-up's send button, WhatsApp's send), and draws the signature along its stroke. Positions are
/// stage points (`WelcomeLoopGeometry`); the view mirrors them in right to left. The canvas's `tap()` and its walk
/// along the signature.
enum WelcomeLoopFingerPath {
    typealias Key = WelcomeLoopKey
    private typealias Places = WelcomeLoopGeometry

    /// The moment each tap presses.
    static let slotTap = 0.38
    static let latexTap = 3.22
    static let shutterTap = 8.2
    static let followUpTap = 10.96
    static let sendTap = 11.71
    /// The signature is drawn between these.
    static let signatureStart = 5.5
    static let signatureLength = 0.75

    static var keys: [Key] {
        var keys = tap(at: Places.slot.mid, time: slotTap)
        keys += tap(at: Places.latexAnswer, time: latexTap)
        keys += signature
        keys += tap(at: Places.shutterCenter, time: shutterTap, from: CGPoint(x: 30, y: 10))
        keys += tap(at: Places.followUpButton.mid, time: followUpTap, from: CGPoint(x: -20, y: 26))
        keys += tap(at: Places.sendButton.mid, time: sendTap, from: CGPoint(x: -24, y: 22))
        let rest = rest
        let waiting = [Key.at(0, dx: rest.x, dy: rest.y, sc: 1, op: 0)]
        return waiting + sorted(keys) + [.at(15, dx: rest.x, dy: rest.y, sc: 1, op: 0)]
    }

    /// Where the finger waits, unseen, between rounds: near the first tap.
    private static var rest: (x: Double, y: Double) {
        (Double(Places.slot.midX) + 26, Double(Places.slot.midY) + 30)
    }

    /// Comes in from `from` (relative), presses at `time`, lifts.
    private static func tap(at point: CGPoint, time: Double, from: CGPoint = CGPoint(x: 26, y: 30)) -> [Key] {
        let across = Double(point.x), down = Double(point.y)
        return [
            .at(time - 0.32, dx: across + Double(from.x), dy: down + Double(from.y), sc: 1, op: 0),
            .at(time - 0.2, op: 1), .at(time - 0.08, sc: 1), .at(time - 0.04, dx: across, dy: down),
            .at(time, sc: 0.78), .at(time + 0.12, dx: across, dy: down, sc: 1, op: 1),
            .at(time + 0.28, dx: across + 6, dy: down + 8, op: 0)
        ]
    }

    /// Along the stroke: 22 steps, each at the time its x is reached, so the finger and the ink move together.
    private static var signature: [Key] {
        let box = Places.signatureBox
        let top = Double(box.minY + Places.phoneRise)
        let left = Double(box.minX)
        let first = WelcomeLoopSignature.start
        var keys: [Key] = [
            .at(5.3, dx: left + Double(first.x) + 10, dy: top + Double(first.y) + 16, sc: 1, op: 0), .at(5.42, op: 1),
            .at(signatureStart, dx: left + Double(first.x), dy: top + Double(first.y))
        ]
        var last = signatureStart
        let width = Double(WelcomeLoopSignature.size.width)
        for point in WelcomeLoopSignature.points(count: 22) {
            let time = max(signatureStart + Double(point.x) / width * signatureLength, last + 0.005)
            last = time
            keys.append(.at(time, .linear, dx: left + Double(point.x), dy: top + Double(point.y)))
        }
        keys += [.at(last, op: 1), .at(last + 0.18, dy: top + 20, op: 0)]
        return keys
    }

    /// In time order; keys at one moment keep their order.
    private static func sorted(_ keys: [Key]) -> [Key] {
        keys.enumerated()
            .sorted { $0.element.time == $1.element.time ? $0.offset < $1.offset : $0.element.time < $1.element.time }
            .map(\.element)
    }
}

private extension CGRect {
    var mid: CGPoint { CGPoint(x: midX, y: midY) }
}
