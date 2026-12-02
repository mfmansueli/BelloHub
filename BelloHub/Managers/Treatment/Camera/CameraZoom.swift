//
//  CameraZoom.swift
//  BelloHub
//

/// The two zooms of the camera. `close` is the sharp 2x of the main lens (only on iPhones that have it): from a little
/// further away a face keeps its proportions, where 1x up close widens the nose and the cheeks.
enum CameraZoom: Double, CaseIterable, Sendable {
    case wide = 1
    case close = 2
}
