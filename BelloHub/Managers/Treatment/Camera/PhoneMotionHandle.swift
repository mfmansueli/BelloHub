//
//  PhoneMotionHandle.swift
//  BelloHub
//

import CoreMotion
import Foundation

/// How the iPhone is held, for the level line and the steady shot (D143g). Core Motion calls back on its own queue, so
/// this lives outside the main actor; `@unchecked Sendable` because the manager is thread-safe by Apple's documentation
/// for start and stop, and nothing else is stored. Nothing is recorded: each measure is read and dropped.
final class PhoneMotionHandle: @unchecked Sendable {
    private let manager = CMMotionManager()
    private let queue: OperationQueue = {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        return queue
    }()

    /// Twenty times a second follows the hand; more would only redraw the line.
    private static let interval = 1.0 / 20
    /// Under this share of gravity in the screen's plane the iPhone points at the floor or the ceiling.
    private static let flatLimit = 0.5

    /// Measures until the listener stops. `brightness` is asked with each measure.
    func readings(brightness: @escaping @Sendable () -> Double?) -> AsyncStream<CameraReading> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            manager.deviceMotionUpdateInterval = Self.interval
            manager.startDeviceMotionUpdates(to: queue) { motion, _ in
                continuation.yield(CameraReading(
                    roll: motion.flatMap { Self.roll(gravityX: $0.gravity.x, gravityY: $0.gravity.y) },
                    rotationRate: motion.map {
                        let rate = $0.rotationRate
                        return (rate.x * rate.x + rate.y * rate.y + rate.z * rate.z).squareRoot()
                    },
                    brightness: brightness()
                ))
            }
            continuation.onTermination = { [weak self] _ in self?.manager.stopDeviceMotionUpdates() }
        }
    }

    /// The lean in degrees from gravity on the screen's axes (upright is x 0, y -1); nil when nearly flat.
    static func roll(gravityX: Double, gravityY: Double) -> Double? {
        guard (gravityX * gravityX + gravityY * gravityY).squareRoot() >= flatLimit else { return nil }
        return atan2(gravityX, -gravityY) * 180 / .pi
    }
}
