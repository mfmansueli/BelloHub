//
//  RecordEventCard.swift
//  BelloHub
//

import SwiftUI

/// A History line that is not a visit (D128): a check-in, a health form, an answer to one of her forms or a link still
/// waiting. The kind and the day on top, with "To see" or "To review" while it is new; what it is; one line of what
/// it says. The whole card opens it.
struct RecordEventCard: View {
    let kindAndDay: String
    let title: Text
    var detail: String?
    var chip: Chip?
    let identifier: String
    var hint: LocalizedStringKey?
    let onOpen: (() -> Void)?

    /// The status beside the kind: new things only, and "Reviewed" for an answer she went through.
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
            case .toSee, .toReview: StatusPalette.attention
            case .reviewed: StatusPalette.completed
            }
        }
    }

    var body: some View {
        if let onOpen {
            Button(action: onOpen) { content }
                .buttonStyle(.plain)
                .accessibilityHint(hint.map { Text($0) } ?? Text(verbatim: ""))
                .accessibilityIdentifier(identifier)
        } else {
            content.accessibilityIdentifier(identifier)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            // The kind and the chip share the line only while both fit whole (ROW-1).
            LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
                Text(verbatim: kindAndDay)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                if let chip { StatusChip(label: chip.label, style: chip.style) }
            }
            title
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                Text(verbatim: detail)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        RecordEventCard(
            kindAndDay: "Check-in · yesterday", title: Text(verbatim: "A little irritated"),
            detail: "“It stung a bit with my usual moisturizer.”", chip: .toSee, identifier: "preview.checkin",
            onOpen: {}
        )
        RecordEventCard(
            kindAndDay: "Health form · 3 Mar 2025", title: Text(verbatim: "Health form answers"),
            detail: "Sent by the client", identifier: "preview.form", onOpen: nil
        )
    }
    .padding()
    .background(Palette.bg)
}
