//
//  VisitPhotosCard.swift
//  BelloHub
//

import SwiftUI

/// The photos of this visit as a grid on the page (D163, V1), each named by its kind, with "+ Add" beside the title. A
/// tap on a photo opens the photo viewer (WORK-11), where she can zoom, change who can see it and share it; a long
/// press changes its kind (D143d). Photos are private unless she shared one, and a shared one says so under it.
/// Compare and Post are round actions under the title.
struct VisitPhotosCard: View {
    let photos: [Photo]
    let formatters: Formatters
    let loadThumbnail: (Photo) async -> Data?
    let onAdd: () -> Void
    let onChangeKind: (PhotoKind, Photo) -> Void
    let onOpen: (Photo) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                "visitDetail.photos", trailing: .add(identifier: "visitDetail.addPhoto", perform: onAdd),
                placement: .inline
            )
            if photos.isEmpty {
                Text("visitDetail.photos.empty")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            } else {
                PhotoTileGrid { ForEach(photos) { photo in tile(photo) } }
            }
            FooterNote(text: "recordHistory.photos.private", icon: nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitDetail.photosCard")
    }

    private func tile(_ photo: Photo) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            RecordPhotoTile(
                photo: photo, label: label(photo), hint: Text("clientRecord.photos.openHint"),
                identifier: "visitDetail.photo.\(photo.id.uuidString)", load: loadThumbnail,
                onChangeKind: { onChangeKind($0, photo) }, onTap: { onOpen(photo) }
            )
            // Part of the tile's own label; the words under it are for the eyes.
            if photo.visibility != .professionalOnly {
                Text(photo.visibility.title)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
            }
        }
    }

    private func label(_ photo: Photo) -> Text {
        Text(verbatim: SpokenLabel.join(
            [photo.kind.title.resolved(in: locale), photo.visibility.title.resolved(in: locale)], locale: locale
        ))
    }
}
