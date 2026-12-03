//
//  RecordEventRow.swift
//  BelloHub
//

import SwiftUI

/// A History line that is not a visit (D128): a check-in, a health form, an answer to one of her forms or a link still
/// waiting. The day and the kind, what it is, one line of what it says, and "To see" or "To review" while it is new.
struct RecordEventRow: View {
    let icon: Icon
    let area: IconTile.Area
    let dayAndKind: String
    let title: Text
    var detail: String?
    var chip: Chip?
    let identifier: String
    var hint: LocalizedStringKey?
    let onOpen: (() -> Void)?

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
            icon: icon, area: area, heading: dayAndKind, identifier: identifier, hint: hint, onOpen: onOpen,
            details: {
                title.foregroundStyle(Palette.ink)
                if let detail { Text(verbatim: detail) }
            }, badges: {
                if let chip { StatusChip(label: chip.label, style: chip.style) }
            }
        )
    }
}

#Preview {
    ListCard {
        RecordEventRow(
            icon: .chat, area: .messages, dayAndKind: "yesterday · Check-in",
            title: Text(verbatim: "A little irritated"),
            detail: "“It stung a bit with my usual moisturizer.”", chip: .toSee, identifier: "preview.checkin",
            onOpen: {}
        )
        RecordEventRow(
            icon: .shield, area: .forms, dayAndKind: "3 Mar 2025 · Health form",
            title: Text(verbatim: "Health form answers"), detail: "Sent by the client", identifier: "preview.form",
            onOpen: nil
        )
    }
    .padding()
    .background(Palette.bg)
}
