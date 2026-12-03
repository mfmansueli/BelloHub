//
//  MistDriftTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("MistDrift")
struct MistDriftTests {
    private let size = CGSize(width: 400, height: 400)

    @Test("Every cloud starts at rest, reaches its far end after its own time and comes back",
          arguments: MistDrift.clouds.indices)
    func thereAndBack(index: Int) {
        let oneWay = MistDrift.oneWay(index)
        #expect(MistDrift.progress(index, elapsed: 0) == 0)
        #expect(abs(MistDrift.progress(index, elapsed: oneWay) - 1) < 0.0001)
        #expect(abs(MistDrift.progress(index, elapsed: oneWay * 2)) < 0.0001)
    }

    @Test("The one speed token sets the fastest and the slowest cloud, and no two go together")
    func speed() {
        let times = MistDrift.clouds.indices.map(MistDrift.oneWay)
        #expect(times.first == Motion.mistOneWay.lowerBound)
        #expect(times.last == Motion.mistOneWay.upperBound)
        #expect(Set(times).count == times.count)
    }

    @Test("At rest a cloud is where the drawing has it; at the far end it has moved and grown",
          arguments: MistDrift.clouds.indices)
    func positions(index: Int) {
        let cloud = MistDrift.clouds[index]
        let rest = MistDrift(index, elapsed: 0, in: size)
        #expect(rest.center == CGPoint(x: cloud.rest.x * 400, y: cloud.rest.y * 400))
        #expect(rest.scale == 1)
        let far = MistDrift(index, elapsed: MistDrift.oneWay(index), in: size)
        #expect(abs(far.center.x - rest.center.x - cloud.travel.width * 400) < 0.01)
        #expect(abs(far.scale - cloud.growth) < 0.0001)
    }
}
