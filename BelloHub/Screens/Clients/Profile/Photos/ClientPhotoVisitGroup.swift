//
//  ClientPhotoVisitGroup.swift
//  BelloHub
//

import SwiftUI

/// One visit's photos on the record's Photos (P1): its day and service as the title, which opens the visit, every photo
/// of it in a grid, and "Create post" when it has a before and after. A visit with no noted day says so on a quieter
/// line under the title (`PhotoVisitTitle`).
struct ClientPhotoVisitGroup: View {
    let visit: VisitSummary
    /// In the order they are drawn.
    let photos: [Photo]
    /// "Dec 3 · Lash lifting", and the note when the visit day was not noted.
    let heading: PhotoVisitTitle
    /// The section's filter, at the end of the first title.
    var filter: AnyView?
    let onOpenVisit: () -> Void
    /// Nil while she picks photos to compare, and for the visit whose result is already at the top.
    let onCreatePost: (() -> Void)?
    /// Her only photo: the width of the screen, named under it.
    var isSingle = false
    var caption: (Photo) -> String = { _ in "" }
    let tile: (Photo, CGFloat, Bool) -> RecordPhotoTile

    @Environment(\.locale) private var locale

    private static let singleAspect: CGFloat = 4 / 5

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(
                title: Text(spoken: heading.title, locale: locale),
                trailing: filter.map { .control($0) } ?? .none, placement: .inline,
                identifier: "clientRecord.photos.openVisit.\(visit.id.uuidString)",
                opening: .init(hint: Text("clientRecord.visit.openHint"), perform: onOpenVisit)
            )
            if let note = heading.note {
                Text(spoken: note, locale: locale)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("clientRecord.photos.visitNote.\(visit.id.uuidString)")
            }
            if isSingle {
                ForEach(photos) { photo in
                    tile(photo, Self.singleAspect, false)
                    Text(spoken: caption(photo), locale: locale)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .frame(maxWidth: .infinity)
                        // The photo already says both.
                        .accessibilityHidden(true)
                }
            } else {
                PhotoTileGrid { ForEach(photos) { photo in tile(photo, 1, true) } }
            }
            if let onCreatePost {
                CreatePostButton(
                    context: [visit.record.serviceName, heading.day],
                    identifier: "clientRecord.photos.createPost.\(visit.id.uuidString)", rank: .link,
                    action: onCreatePost
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.visit.\(visit.id.uuidString)")
    }
}
