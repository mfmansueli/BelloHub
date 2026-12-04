//
//  FormPageRow.swift
//  BelloHub
//

import SwiftUI

/// One moment of a form's line (D163, F3): who answered, with the score ring at the end, or who the link was for and
/// how it is. A tap opens the answer or the link's page.
struct FormPageRow: View {
    let item: FormPageItem
    /// An answer says its version when the form has changed since.
    let currentVersion: Int?
    let formatters: Formatters
    let now: Date
    let isLast: Bool
    let open: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let avatarSize: CGFloat = 40

    var body: some View {
        Button(action: open) {
            TimelineRow(
                day: formatters.dayNumber(item.date), month: formatters.monthShort(item.date),
                date: formatters.recentDate(item.date, now: now), dot: dot, isLast: isLast
            ) { content }
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private var content: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
        return layout {
            PhotoAvatar(name: name, ownerID: clientID, size: Self.avatarSize)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                WordFitTitle(
                    text: name, fonts: [Typography.bodyStrong], color: isOver ? Palette.ink2 : Palette.ink,
                    isHeader: false
                )
                Text(spoken: details, locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                if isNew { StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.pending) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let score { ScoreRing(points: score.points, most: score.maxPoints, size: .small) }
        }
    }

    // MARK: - What it is

    private var identifier: String {
        switch item.kind {
        case .answer(let row): "formAnswers.row.\(row.id.uuidString)"
        case .link(let entry): "formLinks.row.\(entry.id.uuidString)"
        }
    }

    private var clientID: UUID {
        switch item.kind {
        case .answer(let row): row.clientID
        case .link(let entry): entry.link.clientID
        }
    }

    private var name: String {
        let known = switch item.kind {
        case .answer(let row): row.clientName
        case .link(let entry): entry.clientName
        }
        return known ?? LocalizedStringResource("calendar.visit.unknownClient").resolved(in: locale)
    }

    private var isNew: Bool {
        if case .answer(let row) = item.kind { row.isNew } else { false }
    }

    /// A link that ended has nothing more to do: dimmed.
    private var isOver: Bool {
        if case .link(let entry) = item.kind { entry.state.isClosed } else { false }
    }

    /// Filled for an answer, hollow while a link waits.
    private var dot: TimelineDot {
        switch item.kind {
        case .answer: .area(.forms)
        case .link(let entry): entry.state.isClosed ? .quiet : .hollow
        }
    }

    private var score: FormAnswerRow.Points? {
        if case .answer(let row) = item.kind { row.points.first } else { nil }
    }

    // MARK: - Words

    private var details: String {
        switch item.kind {
        case .answer(let row): answerDetails(row)
        case .link(let entry):
            "\(entry.state.title.resolved(in: locale)) · \(when(entry.link, state: entry.state))"
        }
    }

    private func answerDetails(_ row: FormAnswerRow) -> String {
        var parts = [formatters.recentMoment(row.date, now: now)]
        // Seen: gray text, since only what waits for her is a chip (D160).
        if !row.isNew { parts.append(LocalizedStringResource("clientRecord.timeline.reviewed").resolved(in: locale)) }
        if let currentVersion, row.version != currentVersion {
            let version = row.version
            parts.append(
                LocalizedStringResource("forms.health.version", defaultValue: "version \(version)").resolved(in: locale)
            )
        }
        parts += row.points.map { score in
            let points = score.points
            let most = score.maxPoints
            return LocalizedStringResource(
                "formAnswers.points", defaultValue: "\(points) of \(most) points"
            ).resolved(in: locale)
        }
        return parts.joined(separator: " · ")
    }

    /// Until when an open link works; for the others, when it ended.
    private func when(_ link: FormLink, state: FormLinkState) -> String {
        if state.isOpen {
            let day = formatters.recentDate(link.expiresAt, now: now)
            return LocalizedStringResource("formLinks.until", defaultValue: "Works until \(day)").resolved(in: locale)
        }
        return formatters.recentMoment(FormPageItem.date(of: link, state: state), now: now)
    }
}
