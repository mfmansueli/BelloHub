//
//  CameraCaptureError.swift
//  BelloHub
//

/// Why a shot failed. The screen says "that photo did not work, try again".
enum CameraCaptureError: Error, Equatable {
    case unavailable
    case failed
}
