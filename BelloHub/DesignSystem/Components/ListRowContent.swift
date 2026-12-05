//
//  ListRowContent.swift
//  BelloHub
//

import SwiftUI

/// The one layout of a row or a card row (ROW-1, D110): an optional leading picture (an avatar, an icon tile), the
/// title, the lines under it, the row's words (status chips, tags, badges, a small action) on their own line under
/// those, and on the trailing side only what is short in every language: a time, a count, a price in digits, an icon,
/// the chevron, a check.
///
/// Why: a word beside the title shares its width. Beside a long name "First visit" was squeezed into a column one
/// syllable wide ("Pri / mei / ra / visi / ta"), and in German, Turkish or Hindi even a short name left a status chip
/// no room. Under the title a word has the whole width of the text column, so it never breaks inside itself, the
/// words wrap onto a new line together (`FlowLayout`), and the title wraps between whole words. `Accessory` has no case
/// for a word, so a row cannot put one at the end. At the accessibility text sizes the figures (time, count) move under
/// the title too, and the leading picture moves above it, so the title keeps the width (beside a 44 pt icon tile
/// German "Terminanfragen" broke inside the word; SNAP-1's snapshots), with the icons and the chevron at the end of
/// that top line.
/// Nothing is ever cut: every text takes all the lines it needs and the row grows. Follows the reading direction.
///
/// The caller makes the row one element for VoiceOver (its `Button`, `NavigationLink` or
/// `.accessibilityElement(children: .combine)`), as before.
///
/// A row of a list of people (`isPerson`, D160) has more room: `PersonRowMetrics` says how much, and it brings its own
/// space above and below. Screens draw it with `PersonRow`, which also sets the picture.
///
/// A row whose action is running (`.buttonLoading(true)` on its button, as on a `BelloButtonStyle` button) shows a
/// spinner in place of its end icons, keeps its size and ignores taps until the action ends.
struct ListRowContent<Leading: View, Details: View, Badges: View>: View {
    /// What may sit at the end of a row: short in every language, never a word.
    enum Accessory {
        /// A time, a price, a duration or a short count phrase in digits ("10:30", "€45", "3 of 8"), `bodyStrong`
        /// `ink`.
        case figure(String)
        /// A count in a small capsule (Home's rows).
        case count(String)
        /// A decorative icon in a color (a lock, a warning mark).
        case icon(Icon, Color)
        /// The forward chevron of a row that opens a screen.
        case chevron
        /// The check of a chosen row.
        case check
        /// The round mark of a row where any may be chosen: filled with its check once chosen.
        case mark(isOn: Bool)

        fileprivate var isChevron: Bool {
            if case .chevron = self { true } else { false }
        }

        fileprivate var movesUnderTitle: Bool {
            switch self {
            case .figure, .count: true
            case .icon, .chevron, .check, .mark: false
            }
        }
    }

    let title: Text
    var titleFont = Typography.bodyStrong
    var titleColor = Palette.ink
    /// The title's words when they are hers, as long as she wrote them: at large text sizes the title gets smaller
    /// before a word of it breaks.
    var titleWords: String?
    /// The title is a heading (a card's title): a VoiceOver rotor stop.
    var titleIsHeader = false
    var accessories: [Accessory] = []
    /// A small glyph (a color dot, a check) rather than a picture: it stays beside the title at every size, where a
    /// picture moves above it at the accessibility sizes (Tags' dot sat alone on a line above the name, D139k).
    var leadingIsGlyph = false
    /// A row of a list of people (D160): more room, a bigger picture.
    var isPerson = false
    /// Set when the row has controls of its own under the words: the title and its lines are one VoiceOver element with
    /// this identifier, apart from the controls.
    var wordsIdentifier: String?
    @ViewBuilder var leading: Leading
    /// The lines under the title, `meta` in `ink2` unless a line sets its own.
    @ViewBuilder var details: Details
    /// The row's words: chips, tags, a badge, a small action button when the row itself is not a button.
    @ViewBuilder var badges: Badges

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.belloButtonLoading) private var isLoading
    @Environment(\.editMode) private var editMode

    private var stacksFigures: Bool { dynamicTypeSize.isAccessibilitySize }
    private var leadingBeside: Bool { !stacksFigures || leadingIsGlyph }

    private var gap: CGFloat { isPerson ? PersonRowMetrics.gap : Spacing.row }

    var body: some View {
        HStack(spacing: gap) {
            if leadingBeside { leading }
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if stacksFigures { topLine }
                words
                Group(subviews: badges) { words in
                    if !words.isEmpty {
                        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                            ForEach(words) { $0 }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .alignmentGuide(.rowText) { $0[.leading] }
            if !stacksFigures {
                figures
                endIcons
            }
        }
        // A native list starts the row's separator at the row's first text, which is the initials of an avatar with
        // no photo and the name of one with a photo (owner, 2026-12-03). Always the words, whatever leads them.
        .alignmentGuide(.listRowSeparatorLeading) { $0[.rowText] }
        .padding(.vertical, isPerson ? PersonRowMetrics.verticalPadding : 0)
        .frame(minHeight: isPerson ? PersonRowMetrics.minHeight : nil)
    }

    @ViewBuilder
    private var words: some View {
        if let wordsIdentifier {
            lines
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(wordsIdentifier)
        } else {
            lines
        }
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: isPerson ? PersonRowMetrics.lineGap : Spacing.xxs) {
            // At every size, so the title never swaps for another view when the text size changes (F2-11).
            if let titleWords {
                WordFitTitle(text: titleWords, fonts: [titleFont], color: titleColor, isHeader: titleIsHeader)
                    // Tells the accessibility audit this title holds a smaller size on purpose, so a word she wrote
                    // never breaks ("Consentimento" at AX5); the row keeps its own identifier.
                    .accessibilityIdentifier("listRow.titleWords")
            } else {
                title
                    .font(titleFont)
                    .foregroundStyle(titleColor)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(titleIsHeader ? .isHeader : [])
            }
            Group { details }
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if stacksFigures { figures }
        }
    }

    /// At the accessibility text sizes: the leading picture, and the end icons and the chevron at the trailing side of
    /// the same line, above the title, so the title has the row's whole width (beside the chevron German
    /// "Terminanfragen" still broke inside the word on an SE; SNAP-1's snapshots).
    private var topLine: some View {
        HStack(spacing: gap) {
            if !leadingBeside { leading }
            Spacer(minLength: 0)
            endIcons
        }
    }

    @ViewBuilder
    private var endIcons: some View {
        if isLoading {
            ProgressView().tint(Palette.ink2)
        } else {
            ForEach(Array(accessories.enumerated()), id: \.offset) { _, accessory in
                // In a list's edit mode a row does not open: its chevron goes (D139k).
                if !accessory.movesUnderTitle, !(accessory.isChevron && editMode?.wrappedValue.isEditing == true) {
                    view(for: accessory)
                }
            }
        }
    }

    // MARK: - Accessories

    @ViewBuilder
    private var figures: some View {
        ForEach(Array(accessories.enumerated()), id: \.offset) { _, accessory in
            if accessory.movesUnderTitle { view(for: accessory) }
        }
    }

    @ViewBuilder
    private func view(for accessory: Accessory) -> some View {
        switch accessory {
        case .figure(let text):
            Text(verbatim: text)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize()
                .motionNumber(text)
        case .count(let text):
            Text(verbatim: text)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, Spacing.sm)
                .frame(minWidth: 28, minHeight: 28)
                .background(Palette.neutralWash, in: Capsule())
                .fixedSize()
                .motionNumber(text)
        case .icon(let icon, let color):
            Image(icon: icon)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(color)
                .accessibilityHidden(true)
        case .chevron:
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink3)
                .accessibilityHidden(true)
        case .check:
            Image(icon: .check)
                .iconFont(17, weight: .semibold)
                .foregroundStyle(Palette.roseText)
                .accessibilityHidden(true)
        case .mark(let isOn):
            Circle()
                .fill(isOn ? Palette.action : Color.clear)
                .overlay {
                    Circle().strokeBorder(isOn ? Palette.action : Palette.fieldBorder, lineWidth: 1.5)
                }
                .overlay {
                    if isOn { Image(icon: .check).iconFont(12, weight: .bold).foregroundStyle(Palette.onAction) }
                }
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Without some parts

extension ListRowContent where Leading == EmptyView {
    init(
        title: Text, titleFont: TypographyToken = Typography.bodyStrong, titleColor: Color = Palette.ink,
        titleIsHeader: Bool = false, accessories: [Accessory] = [],
        @ViewBuilder details: () -> Details, @ViewBuilder badges: () -> Badges
    ) {
        self.init(
            title: title, titleFont: titleFont, titleColor: titleColor, titleIsHeader: titleIsHeader,
            accessories: accessories,
            leading: { EmptyView() }, details: details, badges: badges
        )
    }
}

extension ListRowContent where Badges == EmptyView {
    init(
        title: Text, titleFont: TypographyToken = Typography.bodyStrong, titleColor: Color = Palette.ink,
        titleIsHeader: Bool = false, accessories: [Accessory] = [], leadingIsGlyph: Bool = false,
        isPerson: Bool = false, @ViewBuilder leading: () -> Leading, @ViewBuilder details: () -> Details
    ) {
        self.init(
            title: title, titleFont: titleFont, titleColor: titleColor, titleIsHeader: titleIsHeader,
            accessories: accessories, leadingIsGlyph: leadingIsGlyph, isPerson: isPerson,
            leading: leading, details: details, badges: { EmptyView() }
        )
    }
}

extension ListRowContent where Leading == EmptyView, Badges == EmptyView {
    init(
        title: Text, titleFont: TypographyToken = Typography.bodyStrong, titleColor: Color = Palette.ink,
        titleIsHeader: Bool = false, accessories: [Accessory] = [], @ViewBuilder details: () -> Details
    ) {
        self.init(
            title: title, titleFont: titleFont, titleColor: titleColor, titleIsHeader: titleIsHeader,
            accessories: accessories,
            leading: { EmptyView() }, details: details, badges: { EmptyView() }
        )
    }
}

#if DEBUG
#Preview {
    ListCard {
        ListRowContent(title: Text(verbatim: "Maria Aparecida dos Santos Oliveira"), accessories: [.figure("10:30")]) {
            Circle().fill(Palette.roseWash).frame(width: 48, height: 48)
        } details: {
            Text(verbatim: "Brazilian Glow Facial · 60 min")
        } badges: {
            StatusChip(label: "catalog.sample.pending", style: StatusPalette.pending)
        }
        .padding(Spacing.md)
        ListRowContent(title: Text(verbatim: "Patch test"), accessories: [.count("3"), .chevron]) {
            Text(verbatim: "Inner arm, 24 hr")
        }
        .padding(Spacing.md)
    }
    .padding()
    .background(Palette.bg)
}
#endif
