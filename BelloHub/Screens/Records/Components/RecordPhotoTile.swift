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
    /// While she picks two photos to compare: the photo's place in the pick, or an empty mark.
    var pick: Pick?
    /// What VoiceOver reads: the kind and what tells this photo from the others.
    let label: Text
    var hint: Text?
    let identifier: String
    let load: (Photo) async -> Data?
    var onChangeKind: ((PhotoKind) -> Void)?
    let onTap: () -> Void

    enum Pick: Equatable {
        case open
        case number(Int)
    }

    /// The kind and what tells it apart, then "From the client" when she sent it.
    private var spokenLabel: Text {
        guard photo.fromClient else { return label }
        return label + Text(verbatim: ", ") + Text("clientRecord.documents.fromClient")
    }

    private var isPicked: Bool {
        if case .number = pick { true } else { false }
    }

    @Environment(\.locale) private var locale
    private static let markSide: CGFloat = 26

    private let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)

    var body: some View {
        Button(action: onTap) {
            Color.clear
                .aspectRatio(aspect, contentMode: .fit)
                .overlay { RecordThumbnail(photo: photo, size: nil, load: load) }
                .overlay(alignment: .topLeading) {
                    if showsKind { PhotoKindBadge(text: Text(photo.kind.title)) }
                }
                // D188 C5: a photo the client sent through a form says so; no new filter, the mark is enough.
                .overlay(alignment: .bottomLeading) {
                    if photo.fromClient {
                        PhotoKindBadge(text: Text("clientRecord.documents.fromClient"))
                            .accessibilityIdentifier("\(identifier).fromClient")
                    }
                }
                .clipShape(shape)
                .overlay {
                    if isPicked { shape.strokeBorder(Palette.action, lineWidth: 3) }
                }
                .overlay(alignment: .bottomTrailing) { mark.padding(Spacing.sm) }
                .contentShape(shape)
        }
        .buttonStyle(.belloRow)
        .contentShape(.contextMenuPreview, shape)
        .photoKindMenu(photo, onChange: onChangeKind)
        .accessibilityLabel(spokenLabel)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityHint(hint ?? Text(verbatim: ""))
        .accessibilityIdentifier(identifier)
    }

    /// Drawn over a photo, so each mark has its own ground.
    @ViewBuilder
    private var mark: some View {
        switch pick {
        case nil: EmptyView()
        case .open:
            Circle().fill(CoverPalette.shade.opacity(CoverPalette.wordsOpacity))
                .overlay { Circle().strokeBorder(PhotoOverlayPalette.ink, lineWidth: 2) }
                .frame(width: Self.markSide, height: Self.markSide)
                .accessibilityHidden(true)
        case .number(let number):
            Text(verbatim: number.formatted(.number.locale(locale)))
                .font(Typography.footnoteStrong)
                .dynamicTypeSize(.large)
                .foregroundStyle(Palette.onAction)
                .frame(width: Self.markSide, height: Self.markSide)
                .background(Palette.action, in: Circle())
                .accessibilityHidden(true)
        }
    }
}
