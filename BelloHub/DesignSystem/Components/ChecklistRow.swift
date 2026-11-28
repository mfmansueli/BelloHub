//
//  ChecklistRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a "what your page needs" list: an icon tile, the requirement, what she has for it, an optional note, and
/// at its end a check when it is done. A suggestion she should look at says "Check" in an amber chip under the words;
/// a missing requirement turns its tile rose. The same row on the setup's Ready step and on Booking page (D115), so the
/// list reads the same before and after the setup. The label of the caller's `Button` or `NavigationLink`, which
/// carries the identifier; it reads as one element ("Your link, bellohub.app/ana, Available, Done").
struct ChecklistRow: View {
    enum Status: Equatable, Sendable {
        /// Set and good to go: a sage check at the end.
        case done
        /// Set, but only as a suggestion she should look at (the starter hours): an amber "Check" chip.
        case attention
        /// Required and not set: a rose tile.
        case missing
        /// Optional and not set: nothing at the end.
        case open
    }

    let icon: Icon
    let title: Text
    var value: Text?
    var note: Text?
    var noteColor = Palette.ink2
    let status: Status
    var showsChevron = true

    @Environment(\.motionPolicy) private var policy

    var body: some View {
        // The check, then the chevron: both short in every language, so they may sit at the end (ROW-1).
        ListRowContent(
            title: title,
            accessories: (status == .done ? [.icon(.checkCircle, Palette.sageText)] : [])
                + (showsChevron ? [.chevron] : [])
        ) {
            IconTile(icon: icon, tint: status == .missing ? .rose : .neutral)
        } details: {
            if let value { value.foregroundStyle(Palette.ink) }
            if let note { note.foregroundStyle(noteColor) }
        } badges: {
            if status == .attention {
                StatusChip(label: "checklist.check", style: StatusPalette.attention)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: status)
        .accessibilityElement(children: .combine)
        .accessibilityValue(spokenStatus)
    }

    /// The check and the rose tile are drawn, not written: VoiceOver hears the state in words.
    private var spokenStatus: Text {
        switch status {
        case .done: Text("checklist.done")
        case .missing: Text("checklist.missing")
        case .attention, .open: Text(verbatim: "")
        }
    }
}

#Preview {
    ListCard(dividerInset: 72) {
        ChecklistRow(
            icon: .link, title: Text(verbatim: "Your link"), value: Text(verbatim: "bellohub.app/ana"),
            note: Text(verbatim: "Available"), noteColor: Palette.sageText, status: .done
        )
        ChecklistRow(
            icon: .clock, title: Text(verbatim: "Hours"), value: Text(verbatim: "Mon to Fri · 09:00–18:00"),
            note: Text(verbatim: "Check them before you share your link"), status: .attention
        )
        ChecklistRow(icon: .scissors, title: Text(verbatim: "Services"), status: .missing)
    }
    .padding()
    .background(Palette.bg)
}
