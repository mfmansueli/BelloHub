//
//  ClientPhotoSessionsCard.swift
//  BelloHub
//

import SwiftUI

/// One treatment in sessions (the canvas): its name, how many sessions and over which months, up to four photos in a
/// row, oldest first, and "Create progress post". The photos carry no kind over them, as drawn: they stand for
/// sessions, and VoiceOver says each one's kind and day.
struct ClientPhotoSessionsCard: View {
    let series: PhotoSessionSeries
    let formatters: Formatters
    let now: Date
    let tile: (Photo) -> RecordPhotoTile
    let onCreatePost: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ListRowContent(title: Text(verbatim: series.title)) {
                Text(spoken: detail, locale: locale)
            }
            .accessibilityElement(children: .combine)
            HStack(spacing: Spacing.sm) {
                ForEach(series.photos) { photo in tile(photo) }
            }
            CreatePostButton(
                title: "recordPhotos.createPost.sessions", context: [series.title],
                identifier: "clientRecord.photos.createPost.sessions.\(series.id.uuidString)", action: onCreatePost
            )
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.sessions.\(series.id.uuidString)")
    }

    /// "6 sessions · Sep – Nov".
    private var detail: String {
        let count = LocalizedStringResource(
            "recordPhotos.sessions", defaultValue: "\(series.sessionCount) sessions"
        ).resolved(in: locale)
        guard let first = series.photos.first, let last = series.photos.last else { return count }
        return "\(count) · \(formatters.monthSpan(from: first.takenAt, to: last.takenAt, now: now))"
    }
}
