//
//  FormWaitingFace.swift
//  BelloHub
//

import SwiftUI

/// One answer that waits for her, in "To see" (D163, F2): the client's face in the ring of the points, the first name,
/// and the points, or the day when the form adds up none. A tap opens the answer.
struct FormWaitingFace: View {
    let row: FormAnswerRow
    let formatters: Formatters
    let now: Date

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .footnote) private var width: CGFloat = 84

    private static let avatarSize: CGFloat = 56

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: Spacing.row))
            : AnyLayout(VStackLayout(spacing: Spacing.xs))
        layout {
            face
            VStack(alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .center, spacing: 0) {
                WordFitTitle(
                    text: firstName, fonts: [Typography.metaStrong], isHeader: false,
                    isCentered: !dynamicTypeSize.isAccessibilitySize
                )
                Text(spoken: detail, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : width, alignment: .top)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var face: some View {
        ZStack {
            PhotoAvatar(name: row.clientName ?? "", ownerID: row.clientID, size: Self.avatarSize)
            if let score = row.points.first {
                ScoreRing(points: score.points, most: score.maxPoints, size: .face)
            }
        }
        .frame(width: ScoreRing.faceSide, height: ScoreRing.faceSide)
    }

    private var firstName: String {
        row.clientName?.split(separator: " ").first.map(String.init) ?? ""
    }

    private var detail: String {
        guard let score = row.points.first else { return formatters.recentDay(row.date, now: now) }
        let points = score.points
        return LocalizedStringResource("formReview.compare.pointsOnly", defaultValue: "\(points) points")
            .resolved(in: locale)
    }
}

#if DEBUG
#Preview {
    HStack {
        FormWaitingFace(
            row: FormAnswerRow(
                id: UUID(), clientID: UUID(), clientName: "Marina Costa", date: .now, version: 1,
                points: [.init(points: 6, maxPoints: 10)], isNew: true
            ),
            formatters: Formatters(locale: Locale(identifier: "en"), timeZone: .current, currencyCode: "EUR"),
            now: .now
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
