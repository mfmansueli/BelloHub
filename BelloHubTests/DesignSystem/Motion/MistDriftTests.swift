//
//  MistDriftTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("MistDrift")
struct MistDriftTests {
    private let size = CGSize(width: 402, height: 874)

    @Test("Every cloud ends its round where it began, so it never jumps", arguments: MistDrift.clouds.indices)
    func closed(index: Int) {
        let stops = MistDrift.clouds[index].stops
        #expect(stops.first?.place == stops.last?.place)
        #expect(stops.first?.time == 0 && stops.last?.time == 1)
        let start = MistDrift.center(index, elapsed: 0, in: size)
        let end = MistDrift.center(index, elapsed: MistDrift.round(index) - 0.0001, in: size)
        #expect(abs(start.x - end.x) < 0.1 && abs(start.y - end.y) < 0.1)
    }

    @Test("The one speed token sets every round, and no two clouds take the same time")
    func speed() {
        let rounds = MistDrift.clouds.indices.map(MistDrift.round)
        #expect(rounds.min() == Motion.mistRound)
        #expect(Set(rounds).count == rounds.count)
    }

    @Test("A cloud passes every stop of its path at its time", arguments: MistDrift.clouds.indices)
    func stops(index: Int) {
        let radius = MistDrift.diameter(in: size) / 2
        for stop in MistDrift.clouds[index].stops.dropLast() {
            let center = MistDrift.center(index, elapsed: stop.time * MistDrift.round(index) + 0.000_001, in: size)
            #expect(abs(center.x - stop.place.x * size.width - radius) < 0.1)
            #expect(abs(center.y - stop.place.y * size.height - radius) < 0.1)
        }
    }

    @Test("A cloud is 64% of the width and never wider than 290 pt")
    func diameter() {
        #expect(abs(MistDrift.diameter(in: size) - 257.28) < 0.01)
        #expect(MistDrift.diameter(in: CGSize(width: 600, height: 900)) == 290)
    }

    @Test("The plain page stays in view at every moment of a round")
    func plainStaysInView() {
        let radius = MistDrift.diameter(in: size) / 2
        for second in stride(from: 0.0, to: 400, by: 2) {
            let centers = MistDrift.clouds.indices.map { MistDrift.center($0, elapsed: second, in: size) }
            var plain = 0
            var all = 0
            for across in stride(from: CGFloat(10), to: size.width, by: 30) {
                for down in stride(from: CGFloat(10), to: size.height, by: 30) {
                    all += 1
                    // Outside every cloud's own disc.
                    if centers.allSatisfy({ hypot($0.x - across, $0.y - down) > radius }) { plain += 1 }
                }
            }
            #expect(Double(plain) / Double(all) >= 0.25, "at \(second) s")
        }
    }
}
