//
//  VisitPhotosCard.swift
//  BelloHub
//

import SwiftUI

/// The photos of this visit, on the page (10V), each named by its kind, with "Add photo" and, when there is a "before"
/// and an "after", a one-tap comparison and "Create post" (D143j), one under the other. A tap on a photo opens the
/// photo viewer (WORK-11), where she can zoom, change who can see it and share it; a long press changes its kind
/// (D143d). Photos are private unless she shared one.
struct VisitPhotosCard: View {
    let photos: [Photo]
    let formatters: Formatters
    let loadThumbnail: (Photo) async -> Data?
    let onAdd: () -> Void
    let onCompare: (Photo, Photo) -> Void
    /// Nil without a before and after.
    let onCreatePost: (() -> Void)?
    let onChangeKind: (PhotoKind, Photo) -> Void
    let onOpen: (Photo) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader("visitDetail.photos", placement: .inline)
            if photos.isEmpty {
                Text("visitDetail.photos.empty")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            } else {
                PhotoTileGrid { ForEach(photos) { photo in tile(photo) } }
            }
            VStack(spacing: Spacing.sm) {
                Button(action: onAdd) {
                    Label { Text("visitDetail.photos.add") } icon: { Image(icon: .camera) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("visitDetail.addPhoto")
                if let pair = PhotoComparisonRules.pairs(photos).first {
                    Button { onCompare(pair.before, pair.after) } label: {
                        Label { Text("visitDetail.photos.compare") } icon: { Image(icon: .compare) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("visitDetail.comparePhotos")
                }
                if let onCreatePost {
                    CreatePostButton(identifier: "visitDetail.createPost", action: onCreatePost)
                }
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
            Text(photo.visibility.title)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        }
    }

    private func label(_ photo: Photo) -> Text {
        Text(verbatim: SpokenLabel.join(
            [photo.kind.title.resolved(in: locale), photo.visibility.title.resolved(in: locale)], locale: locale
        ))
    }
}
