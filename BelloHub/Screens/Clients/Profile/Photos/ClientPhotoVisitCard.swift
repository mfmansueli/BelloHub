//
//  ClientPhotoVisitCard.swift
//  BelloHub
//

import SwiftUI

/// One visit's photos on the record's Photos (the canvas): the service and the day, which open the visit, its before
/// and after large and side by side (one under the other at the accessibility sizes, where a kind's word no longer
/// fits half a card), the rest of its photos, and "Create post" when there is a pair.
struct ClientPhotoVisitCard: View {
    let visit: VisitSummary
    let group: PhotoGroup
    /// The visit's day as the record words it.
    let day: String
    let onOpenVisit: () -> Void
    /// Nil while she picks photos to compare: the card then only holds photos.
    let onCreatePost: (() -> Void)?
    let tile: (Photo, CGFloat) -> RecordPhotoTile

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private var pairLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Spacing.sm)) : AnyLayout(HStackLayout(spacing: Spacing.sm))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            header
            if let pair = group.pair {
                pairLayout {
                    tile(pair.before, RecordPhotoTile.pairAspect)
                    tile(pair.after, RecordPhotoTile.pairAspect)
                }
            }
            if !group.others.isEmpty {
                PhotoTileGrid { ForEach(group.others) { photo in tile(photo, 1) } }
            }
            if group.pair != nil, let onCreatePost {
                CreatePostButton(
                    context: [visit.record.serviceName, day],
                    identifier: "clientRecord.photos.createPost.\(visit.id.uuidString)", action: onCreatePost
                )
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.visit.\(visit.id.uuidString)")
    }

    private var header: some View {
        Button(action: onOpenVisit) {
            ListRowContent(title: Text(verbatim: visit.record.serviceName), accessories: [.chevron]) {
                Text(spoken: day, locale: locale)
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.visit.openHint"))
        .accessibilityIdentifier("clientRecord.photos.openVisit.\(visit.id.uuidString)")
    }
}
