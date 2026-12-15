//
//  EmptyArtDriftTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreFoundation
import Testing

@Suite("EmptyArtDrift")
struct EmptyArtDriftTests {
    @Test("Every part starts at rest, reaches its end and comes back", arguments: EmptyArtDrift.allCases)
    func wayAndBack(part: EmptyArtDrift) {
        #expect(part.pose(at: 0) == EmptyArtDrift.Pose())
        let end = part.pose(at: part.duration)
        #expect(abs(end.across - part.end.across) < 0.001 && abs(end.down - part.end.down) < 0.001)
        #expect(abs(end.scale - part.end.scale) < 0.001 && abs(end.degrees - part.end.degrees) < 0.001)
        let back = part.pose(at: part.duration * 2)
        #expect(abs(back.across) < 0.001 && abs(back.down) < 0.001 && abs(back.scale - 1) < 0.001)
    }

    @Test("No part ever jumps", arguments: EmptyArtDrift.allCases)
    func smooth(part: EmptyArtDrift) {
        var last = part.pose(at: 0)
        for step in 1...600 {
            let pose = part.pose(at: Double(step) / 20)
            #expect(abs(pose.across - last.across) < 0.5 && abs(pose.down - last.down) < 0.5)
            last = pose
        }
    }
}
