//
//  CapturedShot.swift
//  BelloHub
//

import Foundation

/// One photo as the camera (or the photo library) gave it: the bytes, in memory only, and the light and zoom it was
/// taken with. A library photo has no settings.
struct CapturedShot: Equatable, Sendable {
    let data: Data
    var settings: CaptureSettings?
    /// From the photo library, so the day it was taken is in the picture and not the moment it arrives.
    var isImported = false
}
