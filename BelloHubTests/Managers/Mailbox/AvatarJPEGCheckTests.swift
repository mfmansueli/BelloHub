//
//  AvatarJPEGCheckTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AvatarJPEGCheck")
struct AvatarJPEGCheckTests {
    @Test("A 400 x 400 JPEG, as the page sends it, is usable")
    func pageJPEG() {
        #expect(AvatarJPEGCheck.isUsable(TestJPEG.make()))
    }

    @Test("Bytes that are not a picture, or a picture that is not a JPEG, are refused")
    func notAJPEG() {
        #expect(!AvatarJPEGCheck.isUsable(Data("hello".utf8)))
        #expect(!AvatarJPEGCheck.isUsable(Data(repeating: 0xFF, count: 2000)))
        #expect(!AvatarJPEGCheck.isUsable(TestJPEG.png()))
    }

    @Test("A JPEG larger than the most the page may send is refused")
    func tooLarge() {
        #expect(!AvatarJPEGCheck.isUsable(TestJPEG.make(width: AvatarJPEGCheck.maxSide + 1, height: 10)))
        #expect(AvatarJPEGCheck.isUsable(TestJPEG.make(width: AvatarJPEGCheck.maxSide, height: 10)))
    }

    @Test("A JPEG cut in half does not pass")
    func truncated() {
        let whole = TestJPEG.make()
        #expect(!AvatarJPEGCheck.isUsable(whole.prefix(200)))
    }
}
