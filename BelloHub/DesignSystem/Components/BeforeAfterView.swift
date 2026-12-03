//
//  BeforeAfterView.swift
//  BelloHub
//

import SwiftUI

/// What a change does, shown before she confirms it (D126): the old value in a gray box, an arrow, and the new value in
/// a green one. One component for every change that rewrites something she already has (a field updated from a
/// client's answer, a correction after 24 h, a saved answer renamed while in use) and for two moments of one thing (the
/// points of two answers, `look: .outlined`, since neither is better than the other).
///
/// The titles say which is which, so the arrow is decorative. An empty value, old or new, says "Empty" rather than
/// nothing. Every text wraps between whole words: the boxes go one above the other when a word would not fit.
struct BeforeAfterView: View {
    /// How the second box draws.
    enum AfterLook: Sendable {
        /// The new value, read: on green (8L).
        case change
        /// A field she can type in, or two moments of one thing side by side: gray in an outline (12H, 6D).
        case outlined
    }

    /// The field's name ("Products and actives"); nil when the sheet already names it.
    var label: String?
    let before: String?
    let after: String
    /// What the boxes are called; nil says "Before" and "After".
    var beforeTitle: String?
    var afterTitle: String?
    var look = AfterLook.change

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
            BeforeAfterBoxes(
                beforeTitle: beforeTitle ?? LocalizedStringResource("beforeAfter.before").resolved(in: locale),
                before: beforeText,
                afterTitle: afterTitle ?? LocalizedStringResource("beforeAfter.after").resolved(in: locale),
                afterText: afterText,
                look: look
            ) {
                Text(verbatim: afterText)
                    .font(Typography.metaStrong)
                    .foregroundStyle(look == .change ? Palette.sageText : Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken))
        .accessibilityIdentifier("beforeAfter")
    }

    /// "Products and actives. Before: Mandelic acid. After: Mandelic acid, Niacinamide." Without the isolate marks
    /// the interpolation adds around her text: they order the words on screen, and VoiceOver would carry them as
    /// characters (the Arabic audit's label.isolateMarks).
    private var spoken: String {
        let full = [label, change].compactMap(\.self).joined(separator: ". ")
        // The Design System depends only on itself, so not `BidiIsolate.strip`: the same four marks.
        return full.filter { !"\u{2066}\u{2067}\u{2068}\u{2069}".contains($0) }
    }

    private var change: String {
        guard let beforeTitle, let afterTitle else {
            return LocalizedStringResource(
                "beforeAfter.spoken", defaultValue: "Before: \(beforeText). After: \(afterText)."
            ).resolved(in: locale)
        }
        let parts = ["\(beforeTitle): \(beforeText)", "\(afterTitle): \(afterText)"]
        return parts.joined(separator: ". ").replacing("\n", with: ", ")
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
