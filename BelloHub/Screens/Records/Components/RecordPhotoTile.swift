//
//  RecordPhotoTile.swift
//  BelloHub
//

import SwiftUI

/// One photo as a button, for the client's photos and the visit's details: the thumbnail, its kind over the corner
/// (`PhotoKindBadge`) and, on a long press, "Type" (`photoKindMenu`). A tap opens it (or picks it while comparing).
struct RecordPhotoTile: View {
    /// A pair's photo on the canvas (171 x 200 pt): taller than a square, so a face keeps its forehead and chin.
    static let pairAspect: CGFloat = 171 / 200

    let photo: Photo
    var aspect: CGFloat = 1
    /// Off where the photos stand for sessions and a kind over each would only cover it; VoiceOver still says it.
    var showsKind = true
    var isPicked = false
    /// What VoiceOver reads: the kind and what tells this photo from the others.
    let label: Text
    var hint: Text?
    let identifier: String
    let load: (Photo) async -> Data?
    var onChangeKind: ((PhotoKind) -> Void)?
    let onTap: () -> Void

    private let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)

    var body: some View {
        Button(action: onTap) {
            Color.clear
                .aspectRatio(aspect, contentMode: .fit)
                .overlay { RecordThumbnail(photo: photo, size: nil, load: load) }
                .overlay(alignment: .topLeading) {
                    if showsKind { PhotoKindBadge(text: Text(photo.kind.title)) }
                }
                .clipShape(shape)
                .overlay {
                    if isPicked { shape.strokeBorder(Palette.selectionInk, lineWidth: 3) }
                }
                .contentShape(shape)
        }
        .buttonStyle(.belloRow)
        .contentShape(.contextMenuPreview, shape)
        .photoKindMenu(photo, onChange: onChangeKind)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityHint(hint ?? Text(verbatim: ""))
        .accessibilityIdentifier(identifier)
    }
}
