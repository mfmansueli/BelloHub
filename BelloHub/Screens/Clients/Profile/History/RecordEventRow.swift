//
//  RecordEventRow.swift
//  BelloHub
//

import SwiftUI

/// A History line that is not a visit (D128): a check-in, a health form, an answer to one of her forms or a link still
/// waiting. Its day, what it is, one line of what it says, and "To see" or "To review" while it is new.
struct RecordEventRow: View {
    let date: Date?
    let area: IconTile.Area
    let title: String
    var detail: String?
    var chip: Chip?
    let formatters: Formatters
    let now: Date
    var isLast = false
    let identifier: String
    var hint: LocalizedStringKey?
    let onOpen: (() -> Void)?
    @Environment(\.locale) private var locale

    /// New things only: "To see", or the shared "To review" of an answer to her form (`FormLinkStatusChip`, P6).
    enum Chip {
        case toSee
        case toReview
    }

    var body: some View {
        RecordTimelineRow(
            date: date, dot: .area(area), title: title, formatters: formatters, now: now, isLast: isLast,
            identifier: identifier, hint: hint, onOpen: onOpen,
            details: {
                if let detail { Text(spoken: detail, locale: locale) }
            }, badges: {
                switch chip {
                case .toSee: StatusChip(label: "clientRecord.timeline.toSee", style: StatusPalette.pending)
                case .toReview: FormLinkStatusChip(status: .toReview)
                case nil: EmptyView()
                }
            }
        )
    }
}
