//
//  ChoiceCard.swift
//  BelloHub
//

import SwiftUI

/// A card she taps to choose: a profession, where she sees clients, a suggested service, a policy option. Selected
/// cards are raised (`surface`) with a `selectionInk` outline and the action-colored check; the others sit flat on
/// `sunken`. An optional icon tile leads the card (rose while chosen, neutral otherwise) and an optional short detail
/// ("75 min") sits at its end. The change of state animates with the Motion tokens (a fade; the check also grows in
/// when motion is allowed) and gives the selection haptic. Reads as one element ("Esthetician, selected").
///
/// Three layouts: `.row` (the icon beside the words) for a list of choices; `.tile` (the icon over the title, the check
/// at the top corner) for a grid, where the title wraps between words and the card asks for the width of its longest
/// word only (`WordFitLayout`), so a `FittingGrid` keeps two columns while every word fits one; and `.checklist` (a
/// ring before the words that fills with the check) for a list where several are chosen and each row can carry a
/// control at its end (`reservesTrailing` keeps its place). At the accessibility text sizes the checklist's words go
/// under the ring, so they keep the card's whole width.
struct ChoiceCard: View {
    enum Layout: Sendable {
        case row
        case tile
        case checklist
    }

    let title: Text
    let subtitle: Text?
    /// Draws the subtitle in the accent color, for a line that says "this one is yours".
    let emphasizesSubtitle: Bool
    let isSelected: Bool
    let identifier: String?
    var icon: Icon?
    /// Something short at the card's end, in every language (a duration in digits).
    var detail: Text?
    var layout = Layout.row
    /// Keeps the place of a control drawn over the card's end (`.checklist` only).
    var reservesTrailing = false
    /// The title's words, measured by the `.tile` and `.checklist` layouts so none is ever cut; empty when not given.
    var words: [String] = []
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight

    init(
        title: String, subtitle: String? = nil, emphasizesSubtitle: Bool = false, icon: Icon? = nil,
        detail: String? = nil, layout: Layout = .row, isSelected: Bool, identifier: String? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            title: Text(verbatim: title), subtitle: subtitle.map { Text(verbatim: $0) },
            emphasizesSubtitle: emphasizesSubtitle, icon: icon, detail: detail.map { Text(verbatim: $0) },
            isSelected: isSelected, identifier: identifier, action: action
        )
        self.layout = layout
        self.words = layout == .row ? [] : WordFitLayout.words(of: title)
    }

    /// For a title whose spoken form differs from what it shows (a screen's `Text(spoken:locale:)`: a name read
    /// without its bidi isolates), or a localized key.
    init(
        title: Text, subtitle: Text? = nil, emphasizesSubtitle: Bool = false, icon: Icon? = nil, detail: Text? = nil,
        layout: Layout = .row, reservesTrailing: Bool = false, words: [String] = [], isSelected: Bool,
        identifier: String? = nil, action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.emphasizesSubtitle = emphasizesSubtitle
        self.icon = icon
        self.detail = detail
        self.layout = layout
        self.reservesTrailing = reservesTrailing
        self.words = words
        self.isSelected = isSelected
        self.identifier = identifier
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Group {
                switch layout {
                case .row: rowContent
                case .tile: tileContent
                case .checklist: checklistContent
                }
            }
            // A tile takes its grid row's height (`FittingGrid` proposes it), so the cards of a row line up.
            .frame(
                maxWidth: .infinity, minHeight: layout == .tile ? nil : 64,
                maxHeight: layout == .tile ? .infinity : nil, alignment: layout == .tile ? .topLeading : .leading
            )
            .background(isSelected ? Palette.surface : Palette.sunken, in: shape)
            .overlay { shape.strokeBorder(Palette.selectionInk, lineWidth: 1.5).opacity(isSelected ? 1 : 0) }
            .contentShape(shape)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isSelected)
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier ?? "")
    }

    // MARK: - Layouts

    private var rowContent: some View {
        HStack(spacing: Spacing.row) {
            if let icon { IconTile(icon: icon, tint: tileTint) }
            texts
            Spacer(minLength: Spacing.sm)
            if let detail {
                detail.font(Typography.meta).foregroundStyle(Palette.ink2).fixedSize()
            }
            // A detail ("75 min") sits at the row's end, so the check only takes a place while chosen; without one
            // its place is kept, so a subtitle never rewraps under her finger.
            if detail == nil || isSelected { check }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
    }

    private var tileContent: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.sm) {
                if let icon { IconTile(icon: icon, tint: tileTint, side: IconTile.compactSide) }
                Spacer(minLength: 0)
                check
            }
            WordFitLayout {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(Array(words.enumerated()), id: \.offset) { _, word in
                    Text(verbatim: word).font(Typography.metaStrong).fixedSize().hidden()
                }
            }
        }
        .padding(Spacing.row)
    }

    private var checklistContent: some View {
        checklistStack {
            check.overlay { Circle().strokeBorder(Palette.fieldBorder, lineWidth: 1.5).opacity(isSelected ? 0 : 1) }
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                // A word wider than the card keeps whole at the largest size that fits, as `DateFieldRow` does.
                ViewThatFits(in: .horizontal) {
                    ForEach(dynamicTypeSize.stepsDown, id: \.self) { size in
                        titleText
                            .fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...size)
                            .frame(idealWidth: Typography.bodyStrong.widestWord(
                                of: words, at: size, legibilityWeight: legibilityWeight
                            ), alignment: .leading)
                    }
                }
                subtitleText
            }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.trailing, reservesTrailing && !dynamicTypeSize.isAccessibilitySize ? Spacing.touchTarget : 0)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
    }

    private var checklistStack: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
    }

    // MARK: - Parts

    private var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            titleText
            subtitleText
        }
    }

    private var titleText: some View {
        title
            .font(Typography.bodyStrong)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder
    private var subtitleText: some View {
        if let subtitle {
            subtitle
                .font(Typography.meta)
                .foregroundStyle(emphasizesSubtitle ? Palette.roseText : Palette.ink2)
                .multilineTextAlignment(.leading)
        }
    }

    /// The check's place is kept when it is off, so selecting a card never changes its width (a `FittingGrid` would
    /// otherwise switch columns under her finger). It grows in when motion is allowed, and only fades otherwise.
    private var check: some View {
        Image(icon: .check)
            .iconFont(13, weight: .bold)
            .foregroundStyle(Palette.onAction)
            .iconFrame(28)
            .background(Palette.action, in: Circle())
            .scaleEffect(isSelected || !policy.allowsMovement ? 1 : 0.6)
            .opacity(isSelected ? 1 : 0)
            .accessibilityHidden(true)
    }

    private var tileTint: IconTile.Tint {
        isSelected ? .rose : .neutral
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
    }
}

#Preview {
    VStack(spacing: Spacing.row) {
        ChoiceCard(
            title: "My place", subtitle: "Studio, salon or a room at home", icon: .studio, isSelected: true
        ) {}
        ChoiceCard(title: "Home visits", subtitle: "You go to your clients", icon: .homeVisit, isSelected: false) {}
        ChoiceCard(title: "Deep cleansing", detail: "75 min", isSelected: true) {}
        ChoiceCard(title: "Custom facial", subtitle: "60 min", layout: .checklist, isSelected: true) {}
        ChoiceCard(title: "Chemical peel", subtitle: "30 min", layout: .checklist, isSelected: false) {}
        FittingGrid(spacing: Spacing.sm) {
            ChoiceCard(title: "Esthetician", icon: .sparkle, layout: .tile, isSelected: true) {}
            ChoiceCard(title: "Tattoo / PMU", icon: .tattoo, layout: .tile, isSelected: false) {}
        }
    }
    .padding()
    .background(Palette.bg)
}
