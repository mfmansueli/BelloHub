//
//  CaptureMatchRules.swift
//  BelloHub
//

/// Whose light and zoom a new photo copies (D143f): an After copies the latest Before of the same visit that knows its
/// own. Every other photo is taken with automatic light.
enum CaptureMatchRules {
    static func settings(for kind: PhotoKind, thisVisit: [Photo]) -> CaptureSettings? {
        guard kind == .after else { return nil }
        return thisVisit
            .filter { $0.kind == .before && $0.captureSettings != nil }
            .max { $0.takenAt < $1.takenAt }?
            .captureSettings
    }
}
