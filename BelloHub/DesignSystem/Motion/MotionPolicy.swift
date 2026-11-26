//
//  MotionPolicy.swift
//  BelloHub
//

/// Decides what may move. Pure, so the decision matrix is tested without a view
/// (docs/09-MOTION.md sections 6 and 7).
struct MotionPolicy: Equatable {
    var reduceMotion = false
    var lowPowerMode = false
    /// UI tests launch with `-uiTesting`, which turns every animation off so assertions never race them.
    var uiTesting = false
    /// Prefer Cross-Fade Transitions: sliding is the trigger for vestibular disorders even when it is small, so every
    /// travel (a day sliding in, a block rising, a row entering from above, digits rolling) becomes a fade. Presses and
    /// the success pop stay, because nothing travels in them.
    var prefersCrossFade = false
    /// Dim Flashing Lights: no flash of light, whatever else is allowed.
    var dimFlashingLights = false

    /// Offsets, scales, overshoot and arrival rises.
    var allowsMovement: Bool {
        !reduceMotion && !uiTesting
    }

    /// Movement from one place to another (slides, rises, rolling digits, a sweep): movement, unless she prefers
    /// cross-fades.
    var allowsTravel: Bool {
        allowsMovement && !prefersCrossFade
    }

    /// Loops: the hero glow and the unread pulse. Also off in Low Power Mode.
    var allowsAmbient: Bool {
        allowsMovement && !lowPowerMode
    }

    /// Reduce Motion keeps a short crossfade; UI tests keep nothing.
    var allowsFade: Bool {
        !uiTesting
    }

    /// The capture flash: a sudden change of light, so Reduce Motion and Dim Flashing Lights both remove it.
    var allowsFlash: Bool {
        allowsMovement && !dimFlashingLights
    }
}
