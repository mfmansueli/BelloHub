//
//  PhotoProcessingError.swift
//  BelloHub
//

import Foundation

/// Why a photo could not be prepared. The screen says "this picture could not be used" and lets her choose another.
enum PhotoProcessingError: Error, Equatable {
    /// The bytes are not an image the system can decode.
    case unreadable
    /// The image could not be re-encoded.
    case encodingFailed
}
