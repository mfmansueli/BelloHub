//
//  CameraLayoutRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

/// The picture is the full width of every iPhone at 3:4, with the shutter under it (D143b), and the privacy line goes
/// to the review when there is no room (D143h). The rooms are the screen minus the status bar, the 54 pt top bar and
/// the home indicator.
@Suite("CameraLayoutRules")
struct CameraLayoutRulesTests {
    private static let iPhones: [(name: String, room: CGSize)] = [
        ("SE", CGSize(width: 375, height: 667 - 20 - 54)),
        ("13 mini", CGSize(width: 375, height: 812 - 50 - 54 - 34)),
        ("17e", CGSize(width: 390, height: 844 - 47 - 54 - 34)),
        ("15 Pro", CGSize(width: 393, height: 852 - 59 - 54 - 34)),
        ("17", CGSize(width: 402, height: 874 - 62 - 54 - 34)),
        ("11", CGSize(width: 414, height: 896 - 48 - 54 - 34)),
        ("Air", CGSize(width: 420, height: 912 - 68 - 54 - 34)),
        ("17 Pro Max", CGSize(width: 440, height: 956 - 62 - 54 - 34))
    ]

    @Test("On every iPhone the picture is the full width at 3:4 and the shutter fits under it")
    func fullWidth() {
        for (name, room) in Self.iPhones {
            let picture = CameraLayoutRules.preview(in: room)
            #expect(abs(picture.width - room.width) < 0.01, "\(name)")
            #expect(abs(picture.height - room.width * 4 / 3) < 0.01, "\(name)")
            #expect(room.height - picture.height >= CameraLayoutRules.shutterRow, "\(name)")
        }
    }

    @Test("The privacy line sits under the picture on every iPhone but the SE, and never at accessibility sizes")
    func privacy() {
        for (name, room) in Self.iPhones {
            let shows = CameraLayoutRules.showsPrivacy(in: room, isAccessibilitySize: false)
            #expect(shows == (name != "SE"), "\(name)")
            #expect(!CameraLayoutRules.showsPrivacy(in: room, isAccessibilitySize: true), "\(name)")
        }
    }

    @Test("On the review the picture gives way to the choices, down to half its size")
    func review() {
        let room = CGSize(width: 402, height: 724)
        #expect(CameraLayoutRules.reviewPicture(in: room, choices: 60, buttons: 100).height == 536)
        let shorter = CameraLayoutRules.reviewPicture(in: room, choices: 130, buttons: 100)
        #expect(shorter == CGSize(width: 370.5, height: 494))
        #expect(CameraLayoutRules.reviewPicture(in: room, choices: 500, buttons: 300).height == 268)
    }

    @Test("In a window wider than tall the shutter stays on screen and the picture stays 3:4")
    func wideWindow() {
        let room = CGSize(width: 900, height: 600)
        let picture = CameraLayoutRules.preview(in: room)
        #expect(picture.height == 520)
        #expect(picture.width == 390)
    }
}
