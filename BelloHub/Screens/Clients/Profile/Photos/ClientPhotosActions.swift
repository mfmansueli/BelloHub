//
//  ClientPhotosActions.swift
//  BelloHub
//

import Foundation

/// What the record's Photos can open or change, given by the record's screen.
struct ClientPhotosActions {
    let openVisit: (VisitSummary) -> Void
    let compare: (Photo, Photo) -> Void
    /// The tapped photo and the photos shown, in order, for the viewer.
    let openPhoto: (Photo, [Photo]) -> Void
    let createPost: (PhotoPostRequest) -> Void
    let changeKind: (PhotoKind, Photo) -> Void
    /// Gives the photos with no visit their visits.
    let organize: () -> Void
}
