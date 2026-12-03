//
//  ClientPhotoVisitGroup.swift
//  BelloHub
//

import SwiftUI

/// One visit's photos on the record's Photos (P1): its day and service as the title, which opens the visit, every photo
/// of it in a grid, and "Create post" when it has a before and after.
struct ClientPhotoVisitGroup: View {
    let visit: VisitSummary
    /// In the order they are drawn.
    let photos: [Photo]
    /// The visit's day as the record words it.
    let day: String
    /// The section's filter, at the end of the first title.
    var filter: AnyView?
    let onOpenVisit: () -> Void
    /// Nil while she picks photos to compare, and for the visit whose result is already at the top.
    let onCreatePost: (() -> Void)?
    let tile: (Photo, CGFloat) -> RecordPhotoTile

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(
                title: Text(spoken: "\(day) · \(visit.record.serviceName)", locale: locale),
                trailing: filter.map { .control($0) } ?? .none, placement: .inline,
                identifier: "clientRecord.photos.openVisit.\(visit.id.uuidString)",
                opening: .init(hint: Text("clientRecord.visit.openHint"), perform: onOpenVisit)
            )
            PhotoTileGrid { ForEach(photos) { photo in tile(photo, 1) } }
            if let onCreatePost {
                CreatePostButton(
                    context: [visit.record.serviceName, day],
                    identifier: "clientRecord.photos.createPost.\(visit.id.uuidString)", isLink: true,
                    action: onCreatePost
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.visit.\(visit.id.uuidString)")
    }
}
