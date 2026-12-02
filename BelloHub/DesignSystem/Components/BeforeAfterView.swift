//
//  BeforeAfterView.swift
//  BelloHub
//

import SwiftUI

/// What a change does, shown before she confirms it (D126): the field's name, the old value struck through with an
/// arrow, and the new value under it in bold. One component for every change that rewrites something she already
/// has: a field updated from a client's answer, a correction after 24 h, a saved answer renamed while in use.
///
/// The old value is `ink2` (AA on the sunken block, `PaletteContrastTests`) and its strike is not the only cue: the
/// arrow and the order say "before → after", and VoiceOver reads "Before: … After: …", since it does not read the
/// strike. An empty value, old or new, says "Empty" rather than nothing. Every text wraps between whole words.
struct BeforeAfterView: View {
    /// The field's name ("Products and actives"); nil when the sheet already names it.
    var label: String?
    let before: String?
    let after: String

    @Environment(\.locale) private var locale

    private var beforeText: String { shown(before) }

    private var afterText: String { shown(after) }

    private func shown(_ value: String?) -> String {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? LocalizedStringResource("beforeAfter.empty").resolved(in: locale) : trimmed
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if let label {
                Text(verbatim: label)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: beforeText)
                    .font(Typography.meta)
                    .strikethrough(true, color: Palette.ink2)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("beforeAfter.before")
                // An arrow that follows the reading direction (it points left in Arabic).
                Image(icon: .arrowForward)
                    .iconFont(12, weight: .semibold)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            Text(verbatim: afterText)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("beforeAfter.after")
        }
        .padding(Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken))
        .accessibilityIdentifier("beforeAfter")
    }

    /// "Products and actives. Before: Mandelic acid. After: Mandelic acid, Niacinamide." Without the isolate marks
    /// the interpolation adds around her text: they order the words on screen, and VoiceOver would carry them as
    /// characters (the Arabic audit's label.isolateMarks).
    private var spoken: String {
        let change = LocalizedStringResource(
            "beforeAfter.spoken", defaultValue: "Before: \(beforeText). After: \(afterText)."
        ).resolved(in: locale)
        let full = label.map { "\($0). \(change)" } ?? change
        // The Design System depends only on itself, so not `BidiIsolate.strip`: the same four marks.
        return full.filter { !"\u{2066}\u{2067}\u{2068}\u{2069}".contains($0) }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        BeforeAfterView(
            label: "Products and actives", before: "Mandelic acid, Niacinamide",
            after: "Mandelic acid, Niacinamide, Vitamin C"
        )
        BeforeAfterView(before: "Niacinamide", after: "Niacinamide 10%")
        BeforeAfterView(label: "Home routine", before: nil, after: "Gentle cleanser")
    }
    .padding()
    .background(Palette.bg)
}
#endif
