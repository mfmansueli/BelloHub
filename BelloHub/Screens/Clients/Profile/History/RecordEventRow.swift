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

    /// New things only, and "Reviewed" for an answer she went through.
    enum Chip {
        case toSee
        case toReview
        case reviewed

        var label: LocalizedStringKey {
            switch self {
            case .toSee: "clientRecord.timeline.toSee"
            case .toReview: "clientRecord.timeline.toReview"
            case .reviewed: "clientRecord.timeline.reviewed"
            }
        }

        var style: StatusStyle {
            switch self {
            case .toSee, .toReview: StatusPalette.pending
            case .reviewed: StatusPalette.completed
            }
        }
    }

    var body: some View {
        RecordTimelineRow(
            date: date, dot: .area(area), title: title, formatters: formatters, now: now, isLast: isLast,
            identifier: identifier, hint: hint, onOpen: onOpen,
            details: {
                if let detail { Text(spoken: detail, locale: locale) }
            }, badges: {
                if let chip { StatusChip(label: chip.label, style: chip.style) }
            }
        )
    }
}
