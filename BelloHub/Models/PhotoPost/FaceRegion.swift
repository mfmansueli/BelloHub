//
//  FaceRegion.swift
//  BelloHub
//

/// One face found in a photo: the oval that covers it and the band that covers its eyes.
struct FaceRegion: Hashable, Sendable {
    var face: TurnedBox
    var eyes: TurnedBox
}
