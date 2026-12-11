//
//  ChecklistRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a "what your page needs" list: an icon tile, the requirement, what she has for it, an optional note, and
/// at its end a check when it is done. Under the words a chip says how much the row matters until it is done: a missing
/// requirement says "Required" in coral, an optional one not set says "Optional" in grey, and
/// a suggestion she should look at says "Check" in amber (owner, 2026-11-28: only what blocks may read as required), a
/// requirement that is there but waits for its value carries the amber "No price" chip (D256), and the next step of the
/// setup's Ready step shows neither chip nor check (O4).
/// The same row on the setup's Ready step and on Booking page (D115), so the list reads the same before and after the
/// setup. The label of the caller's `Button` or `NavigationLink`, which
/// carries the identifier; it reads as one element ("Your link, bellohub.app/ana, Available, Done").
struct ChecklistRow: View {
    enum Status: Equatable, Sendable {
        /// Set and good to go: a sage check at the end.
        case done
        /// Set, but only as a suggestion she should look at (the starter hours): an amber "Check" chip.
        case attention
        /// Required and not set: a coral "Required" chip.
        case missing
        /// Required, there, but without the value it needs (her services' prices, D256): the amber "No price" chip
        /// (`ValueMissingChip`) instead of "Required", which stays for what does not exist yet (canvas B2).
        case missingValue
        /// Optional and not set: a grey "Optional" chip, nothing at the end.
        case open
        /// The next step, not a failure (the setup's Ready step, O4): no chip and no check; the note says what comes.
        case nextStep
    }

    let icon: Icon
    let area: IconTile.Area
    let title: Text
    var value: Text?
    var note: Text?
    var noteColor = Palette.ink2
    let status: Status
    var showsChevron = true
    /// Lit by a Go online that found it missing (D261): an accent outline around the row. The caller decides how long.
    var isLit = false

    @Environment(\.motionPolicy) private var policy

    var body: some View {
        // The check, then the chevron: both short in every language, so they may sit at the end (ROW-1).
        ListRowContent(
            title: title,
            accessories: (status == .done ? [.icon(.checkCircle, Palette.sageText)] : [])
                + (showsChevron ? [.chevron] : [])
        ) {
            IconTile(icon: icon, area: area)
        } details: {
            if let value { value.foregroundStyle(Palette.ink) }
            if let note { note.foregroundStyle(noteColor) }
        } badges: {
            if status == .missingValue {
                ValueMissingChip()
            } else if let chip = Self.chip(for: status) {
                StatusChip(label: chip.label, style: chip.style)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .overlay {
            if isLit {
                RoundedRectangle(cornerRadius: Radius.control)
                    .strokeBorder(Palette.accent, lineWidth: 2)
                    .padding(Spacing.xxs)
                    .accessibilityHidden(true)
            }
        }
        .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: status)
        // Reduce Motion: the outline comes and stays with no animation (the caller keeps it lit).
        .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.fade) : nil, value: isLit)
        .accessibilityElement(children: .combine)
        .accessibilityValue(spokenStatus)
    }

    /// The chip a status shows under the words; none once it is done (the check says it).
    static func chip(for status: Status) -> (label: LocalizedStringKey, style: StatusStyle)? {
        switch status {
        case .done, .nextStep: nil
        // Its own component, the one chip of a missing value everywhere (`ValueMissingChip`).
        case .missingValue: nil
        case .attention: ("checklist.check", StatusPalette.pending)
        case .missing: ("checklist.required", StatusPalette.attention)
        case .open: ("checklist.optional", StatusPalette.completed)
        }
    }

    /// The check is drawn, not written: VoiceOver hears the state in words (the chips are read).
    private var spokenStatus: Text {
        switch status {
        case .done: Text("checklist.done")
        case .missing, .missingValue: Text("checklist.missing")
        case .attention, .open, .nextStep: Text(verbatim: "")
        }
    }
}

#Preview {
    ListCard(dividerInset: 72) {
        ChecklistRow(
            icon: .link, area: .agenda, title: Text(verbatim: "Your link"), value: Text(verbatim: "bellohub.app/ana"),
            note: Text(verbatim: "Available"), noteColor: Palette.sageText, status: .done
        )
        ChecklistRow(
            icon: .clock, area: .agenda, title: Text(verbatim: "Hours"),
            value: Text(verbatim: "Mon to Fri · 09:00–18:00"),
            note: Text(verbatim: "Check them before you share your link"), status: .attention
        )
        ChecklistRow(icon: .scissors, area: .rest, title: Text(verbatim: "Services"), status: .missing)
        ChecklistRow(
            icon: .mapPin, area: .agenda, title: Text(verbatim: "Where you see clients"),
            note: Text(verbatim: "Add your address."),
            status: .open
        )
    }
    .padding()
    .background(Palette.bg)
}
