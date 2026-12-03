//
//  ClientPhotoSessionsCard.swift
//  BelloHub
//

import SwiftUI

/// One treatment in sessions (D161 P1): its name and how many sessions as the title, over which months, up to four
/// photos in a row, oldest first, and "Create progress post". The photos carry no kind over them, as drawn: they stand
/// for sessions, and VoiceOver says each one's kind and day.
struct ClientPhotoSessionsCard: View {
    let series: PhotoSessionSeries
    let formatters: Formatters
    let now: Date
    let tile: (Photo) -> RecordPhotoTile
    let onCreatePost: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                SectionHeader(title: Text(spoken: title, locale: locale), placement: .inline)
                if let span {
                    Text(spoken: span, locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: Spacing.sm) {
                ForEach(series.photos) { photo in tile(photo) }
            }
            CreatePostButton(
                title: "recordPhotos.createPost.sessions", context: [series.title],
                identifier: "clientRecord.photos.createPost.sessions.\(series.id.uuidString)", rank: .link,
                action: onCreatePost
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.sessions.\(series.id.uuidString)")
    }

    /// "Chemical peel · 6 sessions".
    private var title: String {
        let count = LocalizedStringResource(
            "recordPhotos.sessions", defaultValue: "\(series.sessionCount) sessions"
        ).resolved(in: locale)
        return "\(series.title) · \(count)"
    }

    /// "Sep – Nov".
    private var span: String? {
        guard let first = series.photos.first, let last = series.photos.last else { return nil }
        return formatters.monthSpan(from: first.takenAt, to: last.takenAt, now: now)
    }
}
