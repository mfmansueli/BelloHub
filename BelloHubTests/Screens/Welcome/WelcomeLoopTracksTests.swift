//
//  WelcomeLoopTracksTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// The welcome loop's timeline (D194): every piece ends where it starts, so the loop has no cut; each beat's main
/// moment shows what the beat is about; the curves are the app's.
@Suite("WelcomeLoopTracks")
struct WelcomeLoopTracksTests {
    @Test("Every piece's track ends where it starts", arguments: WelcomeLoopPart.allCases)
    func everyTrackIsSeamless(part: WelcomeLoopPart) throws {
        let track = try #require(WelcomeLoopTracks.all[part])
        #expect(track.isSeamless, "\(part) jumps at the loop's end")
        let first = track.frame(at: 0)
        let last = track.frame(at: 14.9999)
        for (start, end) in zip(values(first), values(last)) {
            #expect(abs(start - end) < 0.01, "\(part): \(start) at 0 s, \(end) at the end")
        }
    }

    @Test("The loop opens on the agenda with the free 10:00, and nothing else on the card")
    func opensOnTheAgenda() {
        #expect(frame(.agendaRest, at: 0).opacity == 1)
        #expect(frame(.freeBox, at: 0).opacity == 1)
        #expect(!frame(.recordHeader, at: 0).isShown)
        #expect(!frame(.bookedRow, at: 0).isShown)
        #expect(frame(.cardHeight, at: 0).length == Double(WelcomeLoopGeometry.agendaHeight))
        #expect(frame(.clientPhone, at: 0).opacity == 1)
    }

    @Test("Each beat's main moment shows its result")
    func keyMomentsShowTheirResult() {
        #expect(frame(.bookedRow, at: WelcomeLoopBeat.booking.keyMoment).opacity == 1, "her booking in the agenda")
        #expect(!frame(.freeBox, at: WelcomeLoopBeat.booking.keyMoment).isShown)
        let flag = frame(.allergyFlag, at: WelcomeLoopBeat.form.keyMoment)
        #expect(flag.opacity == 1 && abs(flag.scaleX - 1) < 0.02, "the allergy flag in place")
        #expect(frame(.documentRow, at: WelcomeLoopBeat.consent.keyMoment).opacity == 1, "the signed consent")
        #expect(!frame(.signatureGhost, at: WelcomeLoopBeat.consent.keyMoment).isShown)
        let photos = WelcomeLoopBeat.photos.keyMoment
        #expect(frame(.compare, at: photos).opacity == 1, "the before and after")
        #expect(frame(.divider, at: photos).dx == 0.5 && frame(.divider, at: photos).scaleY == 1)
        #expect(frame(.compareLabels, at: photos).opacity == 1)
        #expect(frame(.sentBubble, at: WelcomeLoopBeat.followUp.keyMoment).opacity == 1, "the message sent")
        #expect(frame(.chat, at: WelcomeLoopBeat.followUp.keyMoment).opacity == 1)
        #expect(frame(.seal, at: WelcomeLoopBeat.record.keyMoment).opacity == 1, "the mark on the complete record")
        #expect(frame(.followUpSent, at: WelcomeLoopBeat.record.keyMoment).opacity == 1)
    }

    @Test("Her finger is unseen at the loop's start and on screen at each tap")
    func fingerTaps() {
        #expect(!frame(.finger, at: 0).isShown)
        for tap in [
            WelcomeLoopFingerPath.slotTap, WelcomeLoopFingerPath.latexTap, WelcomeLoopFingerPath.shutterTap,
            WelcomeLoopFingerPath.followUpTap, WelcomeLoopFingerPath.sendTap
        ] {
            #expect(frame(.finger, at: tap).opacity == 1, "no finger at \(tap) s")
        }
        let slot = frame(.finger, at: WelcomeLoopFingerPath.slotTap)
        #expect(abs(slot.dx - Double(WelcomeLoopGeometry.slot.midX)) < 0.5)
        #expect(abs(slot.dy - Double(WelcomeLoopGeometry.slot.midY)) < 0.5)
    }

    @Test("The signature's ink is drawn as the finger moves, then hidden while its copy flies")
    func signatureInk() {
        let start = WelcomeLoopFingerPath.signatureStart
        let width = -Double(WelcomeLoopSignature.size.width)
        #expect(frame(.signatureInk, at: start).dx == width)
        #expect(frame(.signatureInk, at: start + WelcomeLoopFingerPath.signatureLength).dx == 0)
        #expect(!frame(.signatureInk, at: 6.5).isShown)
        #expect(frame(.signatureGhost, at: 6.5).isShown)
    }

    @Test("A track interpolates between keyframes, jumps at two keyframes at one moment, and wraps")
    func trackRules() {
        let track = WelcomeLoopTrack([
            .at(1, .linear, op: 0), .at(3, .linear, op: 1), .at(5, op: 1), .at(5, op: 0)
        ], length: 10)
        #expect(track.value(.opacity, at: 2) == 0.5)
        #expect(track.value(.opacity, at: 4.99) == 1)
        #expect(track.value(.opacity, at: 5.01) == 0)
        #expect(track.value(.opacity, at: 12) == 0.5, "12 s is 2 s of the next round")
        #expect(track.value(.dx, at: 4) == 0, "a property with no keyframe rests")
        #expect(track.isSeamless, "it starts and ends hidden")
        #expect(!WelcomeLoopTrack([.at(0, op: 0), .at(10, op: 1)], length: 10).isSeamless)
    }

    @Test("The curves start at 0 and end at 1; soft overshoots, the others never leave 0...1")
    func curves() {
        for curve in [WelcomeLoopCurve.linear, .ease, .soft, .inOut, .accelerate, .standard, .sweep] {
            #expect(abs(curve.value(at: 0)) < 0.0001, "\(curve)")
            #expect(abs(curve.value(at: 1) - 1) < 0.0001, "\(curve)")
        }
        #expect(WelcomeLoopCurve.linear.value(at: 0.3) == 0.3)
        let samples = stride(from: 0.0, through: 1.0, by: 0.01)
        #expect(samples.contains { WelcomeLoopCurve.soft.value(at: $0) > 1.001 }, "soft settles back")
        #expect(samples.allSatisfy { (0...1.0001).contains(WelcomeLoopCurve.ease.value(at: $0)) })
        #expect(WelcomeLoopCurve.ease.value(at: 0.5) > 0.5, "ease out: most of the way early")
        #expect(WelcomeLoopCurve.accelerate.value(at: 0.5) < 0.5, "accelerate: slow start")
    }

    @Test("The signature's points follow its stroke to its end")
    func signaturePoints() throws {
        let points = WelcomeLoopSignature.points(count: 22)
        #expect(points.count == 22)
        let last = try #require(points.last)
        let end = try #require(WelcomeLoopSignature.pieces.last?.end)
        #expect(abs(last.x - end.x) < 0.5 && abs(last.y - end.y) < 0.5)
        let inside = CGRect(origin: .zero, size: WelcomeLoopSignature.size).insetBy(dx: -1, dy: -1)
        #expect(points.allSatisfy { inside.contains($0) })
    }

    @Test("A place mirrors in right to left inside the stage")
    func mirroring() {
        let rect = CGRect(x: 10, y: 20, width: 100, height: 30)
        let mirrored = WelcomeLoopGeometry.mirrored(rect, isRightToLeft: true)
        #expect(mirrored == CGRect(x: WelcomeLoopGeometry.width - 110, y: 20, width: 100, height: 30))
        #expect(WelcomeLoopGeometry.mirrored(rect, isRightToLeft: false) == rect)
    }

    // MARK: - Helpers

    private func frame(_ part: WelcomeLoopPart, at time: Double) -> WelcomeLoopFrame {
        WelcomeLoopTracks.frame(part, at: time)
    }

    private func values(_ frame: WelcomeLoopFrame) -> [Double] {
        [frame.dx, frame.dy, frame.scaleX, frame.scaleY, frame.rotation, frame.opacity, frame.length]
    }
}
