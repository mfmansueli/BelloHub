//
//  ScriptedCameraCaptureTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The UI tests' camera: what each launch state measures, so a test that sees a state knows it was asked for.
@MainActor
@Suite("ScriptedCameraCapture")
struct ScriptedCameraCaptureTests {
    private func firstReading(_ camera: ScriptedCameraCapture) async -> CameraReading? {
        for await reading in camera.readings() { return reading }
        return nil
    }

    @Test("States are read from the launch argument; unknown words are ignored")
    func states() {
        #expect(ScriptedCameraState(option: nil) == [])
        #expect(ScriptedCameraState(option: "tilted,zoom,nothing") == [.tilted, .zoom])
    }

    @Test("By default it is held straight in good light, with no 2x")
    func plain() async {
        let camera = ScriptedCameraCapture()
        #expect(await firstReading(camera) == CameraReading(roll: 0, rotationRate: 0, brightness: 8))
        #expect(await camera.zooms() == [.wide])
    }

    @Test("A dark room is bright once the flash is on")
    func lowLight() async throws {
        let camera = ScriptedCameraCapture(state: [.lowLight, .tilted, .shaky, .zoom])
        let dark = try #require(await firstReading(camera))
        #expect(LowLightRules.isLow(brightness: dark.brightness, wasLow: false))
        #expect(LevelRules.state(roll: dark.roll, previous: .hidden) == .tilted(-7))
        #expect(!SteadyRules.isSteady(rotationRate: dark.rotationRate))
        #expect(await camera.zooms() == CameraZoom.allCases)
        camera.setFlash(true)
        let lit = try #require(await firstReading(camera))
        #expect(!LowLightRules.isLow(brightness: lit.brightness, wasLow: true))
    }

    @Test("A shot carries the light it was taken with, also when it was held")
    func settings() async throws {
        let camera = ScriptedCameraCapture()
        let automatic = try #require(try await camera.capture().settings)
        var other = automatic
        other.iso = 400
        await camera.lock(to: other)
        #expect(try await camera.capture().settings == other)
        await camera.unlock()
        #expect(try await camera.capture().settings == automatic)
    }
}
