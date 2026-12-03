//
//  ClientPhotosCompareBar.swift
//  BelloHub
//

import SwiftUI

/// What she can make of the record's photos: Compare and, once there is a result to show, "Create post" with the latest
/// before and after (D143q), in orange (D161 P1). Side by side while both fit on one line, one under the other when
/// they do not. Compare stands alone at the trailing edge until then.
struct ClientPhotosCompareBar: View {
    /// Nil while she has no before and after.
    let latestPost: PhotoPostRequest?
    /// A photo's kind and day, so VoiceOver says which two the post has.
    let describe: (Photo) -> String
    let onCompare: () -> Void
    let onCreatePost: (PhotoPostRequest) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if let latestPost {
            FittingRow {
                compare { pairedLabel }
                    .fittingRowFlexible()
                CreatePostButton(
                    context: latestPost.photos.map(describe), identifier: "clientRecord.photos.createLatestPost",
                    rank: .primary
                ) { onCreatePost(latestPost) }
                    .fittingRowFlexible()
            }
        } else {
            compare { fullLabel }
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func compare(@ViewBuilder label: () -> some View) -> some View {
        Button(action: onCompare, label: label)
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("clientRecord.photos.compare")
    }

    private var fullLabel: some View {
        Label { Text("clientRecord.photos.compare") } icon: { Image(icon: .compare) }
    }

    /// Without its symbol at the accessibility sizes, as `CreatePostButton` beside it.
    @ViewBuilder
    private var pairedLabel: some View {
        if dynamicTypeSize.isAccessibilitySize {
            Text("clientRecord.photos.compare")
        } else {
            fullLabel
        }
    }
}
