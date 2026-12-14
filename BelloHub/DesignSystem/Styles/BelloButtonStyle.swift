//
//  BelloButtonStyle.swift
//  BelloHub
//

import SwiftUI

/// The one button style and the single owner of the button hierarchy (D107, BTN-1: the native iOS 26 look). Screens
/// pick a level through the static helpers (`.belloPrimary`, `.belloSecondary`, ...) and never build a button look by
/// hand:
///
/// 1. **Primary** (`.belloPrimary`): prominent glass (`.glassProminent`) in `Palette.action` with the `onAction` label.
///    At most one per screen or sheet.
/// 2. **Secondary** (`.belloSecondary`; `.belloOnHero` on the dark hero): neutral glass (`.glass`), ink label, no
///    border.
/// 3. **Tertiary** (`.belloTertiary`, full width under a primary; `.belloLink`, compact, inline in a row or a header):
///    text only in `roseText`, for light actions (See all, Skip, Not now, links); red with `role: .destructive`, where
///    a drawing ends a screen with "Cancel appointment" or "Delete field" in plain red words.
/// 4. **Destructive**: `.belloDestructive` is neutral glass with the red label for the first step (the button that
///    opens the confirmation); `.belloDestructiveConfirm` is the prominent red glass of the final confirmation only.
/// 5. **Attention** (`.belloAttention`): prominent amber glass with the amber label, for the one button that takes her
///    to what still blocks the screen's action (the visit's "2 missing", D163). It stands in for the primary while
///    that action waits, so a screen never shows both orange and amber.
///
/// Chips (`.belloChip(selected:)`) are choices, not actions, and keep their own look.
///
/// Why a primitive style wrapping the system's glass styles instead of drawing glass by hand: the system draws the
/// press, focus and disabled states, the Increase Contrast rim and the interactive glass exactly as Apple's apps do, so
/// the app gets them for free and keeps getting them when iOS changes. What the system does not give us is added here:
/// the full-width label that wraps at every text size (never truncated, AX5 included), the 56 pt glove size under
/// `.controlSize(.large)` (the treatment flow), the measured label colors (the system's white on the brand orange is
/// 3.9:1), a spinner inside the button while it works (`.buttonLoading(_:)`), the light tap haptic, and an opaque
/// fallback when Reduce Transparency is on (glass falls back to solid fills measured by `PaletteContrastTests`).
struct BelloButtonStyle: PrimitiveButtonStyle {
    enum Variant: Equatable {
        case primary
        case secondary
        case tertiary
        /// The tertiary level sized to its words (at least 44 x 44 pt): a "See all" in a header, a link in a row.
        case link
        /// Secondary on the dark hero surface: neutral glass kept dark in both appearances, hero ink label.
        case onHero
        /// First step of a destructive action: neutral glass, red label.
        case destructive
        /// Final confirmation of a destructive action: prominent red glass, white label.
        case destructiveConfirm
        /// What still blocks the screen's action: prominent amber glass, amber label.
        case attention
        /// Filter chip. `selected` gives it the selection fill, label and ring; `look` the option picker's check or the
        /// dashed "+ New option" chip.
        case chip(selected: Bool, look: ChipLook = .plain)
    }

    var variant: Variant = .primary
    /// A link that stands second beside another ("Not now" after "See plans"): ink instead of the accent.
    var isQuiet = false
    /// A link on the dark hero (`.belloOnHeroLink`): the hero's ink, measured on its gradient, instead of the accent.
    var isOnHero = false
    /// A glass level with smaller words and a tighter side inset, for up to three short actions side by side in one
    /// row (a visit to close: Completed, No-show, Cancel). Same 44 pt height as the regular glass.
    var isCompact = false

    /// The height of a one-line glass level at the regular size (52 pt): the primary capsule, and the Sign in with
    /// Apple capsule beside it (`AppleSignInButton`), so the two read as one hierarchy (D114). Measured by
    /// `AppleSignInButtonTests`.
    static let standardHeight: CGFloat = Spacing.touchTarget + Spacing.sm

    func makeBody(configuration: Configuration) -> some View {
        StyledButton(
            configuration: configuration, variant: variant, isQuiet: isQuiet, isCompact: isCompact, isOnHero: isOnHero
        )
    }
}

extension PrimitiveButtonStyle where Self == BelloButtonStyle {
    static var belloPrimary: BelloButtonStyle { BelloButtonStyle(variant: .primary) }
    static var belloSecondary: BelloButtonStyle { BelloButtonStyle(variant: .secondary) }
    static var belloTertiary: BelloButtonStyle { BelloButtonStyle(variant: .tertiary) }
    static var belloLink: BelloButtonStyle { BelloButtonStyle(variant: .link) }
    static var belloQuietLink: BelloButtonStyle { BelloButtonStyle(variant: .link, isQuiet: true) }
    static var belloOnHero: BelloButtonStyle { BelloButtonStyle(variant: .onHero) }
    /// A quiet text link on the dark hero ("See what's missing" under the page status, D261).
    static var belloOnHeroLink: BelloButtonStyle { BelloButtonStyle(variant: .link, isOnHero: true) }
    static var belloDestructive: BelloButtonStyle { BelloButtonStyle(variant: .destructive) }
    static var belloDestructiveConfirm: BelloButtonStyle { BelloButtonStyle(variant: .destructiveConfirm) }
    static var belloAttention: BelloButtonStyle { BelloButtonStyle(variant: .attention) }
    /// The secondary glass, small, for a row of short actions (`isCompact`).
    static var belloCompactSecondary: BelloButtonStyle { BelloButtonStyle(variant: .secondary, isCompact: true) }
    /// The hero's glass, small, for its pair of short actions (Copy and Share on the booking link card, MR-BB13).
    static var belloCompactOnHero: BelloButtonStyle { BelloButtonStyle(variant: .onHero, isCompact: true) }
    /// The first destructive step, small, beside `belloCompactSecondary` buttons.
    static var belloCompactDestructive: BelloButtonStyle { BelloButtonStyle(variant: .destructive, isCompact: true) }
    static func belloChip(selected: Bool) -> BelloButtonStyle { BelloButtonStyle(variant: .chip(selected: selected)) }
    /// Something she keeps with one tap: a chosen one shows a check before its word (10R).
    static func belloOptionChip(selected: Bool) -> BelloButtonStyle {
        BelloButtonStyle(variant: .chip(selected: selected, look: .checked))
    }
    /// The dashed "+ New option" chip at the end of a row of options.
    static var belloAddChip: BelloButtonStyle { BelloButtonStyle(variant: .chip(selected: false, look: .add)) }
}

// MARK: - Styled button

extension BelloButtonStyle {
    /// The button a variant draws. A view, not the style itself, so it can read the environment and keep the tap count
    /// the haptic follows.
    struct StyledButton: View {
        let configuration: Configuration
        let variant: Variant
        var isQuiet = false
        var isCompact = false
        var isOnHero = false

        @State private var taps = 0
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.controlSize) private var controlSize
        @Environment(\.reducesTransparency) private var reduceTransparency
        @Environment(\.belloButtonLoading) private var isLoading
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize
        @Environment(\.isOnMist) private var isOnMist

        var body: some View {
            switch variant {
            case let .chip(selected, look):
                Button(role: configuration.role, action: tap) { configuration.label }
                    .buttonStyle(ChipStyle(selected: selected, look: look))
            case .tertiary, .link:
                Button(role: configuration.role, action: tap) { label }
                    .buttonStyle(TextStyle())
            default:
                glass
            }
        }

        // MARK: - Glass levels

        @ViewBuilder
        private var glass: some View {
            let button = Button(role: configuration.role, action: tap) { label }
                .allowsHitTesting(!isLoading)
                .controlSize(controlSize >= .large ? .extraLarge : .large)
                .buttonBorderShape(borderShape)
            if reduceTransparency {
                button.buttonStyle(SolidStyle(fill: solidFill, border: solidBorder))
            } else if isProminent {
                button.buttonStyle(.glassProminent).tint(prominentTint)
            } else if variant == .onHero {
                // Glass takes its look from what is behind it and from the appearance; the hero is dark in both
                // appearances (blue and purple in light, graphite in dark), so the glass is kept dark too and the white
                // hero ink stays readable on it.
                button.buttonStyle(.glass).environment(\.colorScheme, .dark)
            } else {
                button.buttonStyle(.glass)
            }
        }

        /// The label every level shares: full width, centered, wrapping instead of truncating at the large text sizes,
        /// the level's measured color, and a spinner over it while the action runs (the words stay for VoiceOver).
        private var label: some View {
            configuration.label
                // At the accessibility sizes the icon goes above words that would not fit beside it, so they have the
                // whole width; words that fit keep their icon on their line.
                .labelStyle(IconAboveLabelStyle(mayGoAbove: dynamicTypeSize.isAccessibilitySize))
                .font(font)
                .foregroundStyle(isLoading ? AnyShapeStyle(.clear) : AnyShapeStyle(foreground))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: minLabelWidth, maxWidth: variant == .link ? nil : .infinity, minHeight: minLabelHeight)
                // The system's extra-large glass is 52 pt with one line; 2 pt more on each side reach the 56 pt glove
                // size of the treatment flow (measured by `BelloButtonStyleTests`).
                .padding(.vertical, isGloveGlass ? Spacing.xxs : 0)
                .padding(.horizontal, labelOutset)
                .overlay {
                    if isLoading { ProgressView().tint(foreground) }
                }
                // A spinner a screen puts in the label itself takes the label color, never the fill's tint.
                .tint(foreground)
                // The system dims a disabled glass only through its own label color, which the measured color above
                // replaces, so a disabled glass button kept full-ink words and looked tappable ("Use phone number
                // instead" while Apple works). The same dimming as `SolidStyle`, `ChipStyle` and `TextStyle`; an
                // inactive control is outside WCAG's contrast minimum.
                .opacity(isEnabled ? 1 : 0.4)
        }

        private func tap() {
            guard !isLoading else { return }
            taps += 1
            configuration.trigger()
        }

        // MARK: - Metrics

        /// A capsule, and a rounded rectangle at the accessibility text sizes: a capsule keeps its words clear of its
        /// round ends, so a label of two or three lines lost a third of the width and broke inside a word
        /// ("Buchungsseit|e öffnen", "notificacione|s" on an SE at accessibility3; SNAP-1's snapshots).
        private var borderShape: ButtonBorderShape {
            dynamicTypeSize.isAccessibilitySize ? .roundedRectangle(radius: Radius.card) : .capsule
        }

        /// The glass keeps a capsule's side inset (about 34 pt) even with the rounded rectangle; at the accessibility
        /// sizes the label takes 16 pt of it back on each side, which the long words above need, and still clears the
        /// corners.
        private var labelOutset: CGFloat {
            let isGlassLevel = variant != .tertiary && variant != .link
            guard isGlassLevel, !reduceTransparency else { return 0 }
            if dynamicTypeSize.isAccessibilitySize { return -Spacing.md }
            // Small: half of the capsule's side inset goes back to the words, so three short ones share a row.
            return isSmall ? -Spacing.sm : 0
        }

        /// Small only at the regular size: at the glove size (the treatment flow) every glass keeps its 56 pt words.
        private var isSmall: Bool {
            isCompact && controlSize < .large
        }

        private var isGloveGlass: Bool {
            controlSize >= .large && variant != .tertiary && variant != .link
        }

        private var isProminent: Bool {
            variant == .primary || variant == .destructiveConfirm || variant == .attention
        }

        /// The tertiary text button keeps the 56 pt row it always had under a primary; the glass levels get their
        /// height from the system's `.large` / `.extraLarge` sizes (`BelloButtonStyleTests` measures 44 pt and up,
        /// 56 pt and up for the glove size).
        private var minLabelHeight: CGFloat? {
            switch variant {
            case .tertiary: Spacing.gloveTarget
            // A link in the treatment flow keeps the glove size of every control there.
            case .link: Spacing.target(for: controlSize)
            default: nil
            }
        }

        /// A short link ("إملاء", Dictate in Arabic) still answers as wide as it is tall.
        private var minLabelWidth: CGFloat? {
            variant == .link ? Spacing.target(for: controlSize) : nil
        }

        private var font: TypographyToken {
            if isSmall { return Typography.metaStrong }
            switch variant {
            case .tertiary: return Typography.calloutStrong
            case .link: return Typography.metaStrong
            default: return Typography.bodyStrong
            }
        }

        // MARK: - Colors

        private var foreground: Color {
            switch variant {
            case .primary: Palette.onAction
            case .secondary, .chip: Palette.ink
            case .tertiary, .link:
                if configuration.role == .destructive {
                    Palette.coralText
                } else if isOnHero {
                    HeroPalette.ink
                } else if isQuiet {
                    Palette.ink
                } else {
                    isOnMist ? Palette.roseDeepText : Palette.roseText
                }
            case .onHero: HeroPalette.ink
            case .destructive: Palette.coralText
            case .destructiveConfirm: Palette.onDestructive
            case .attention: Palette.amberText
            }
        }

        private var prominentTint: Color {
            switch variant {
            case .destructiveConfirm: Palette.destructiveFill
            case .attention: Palette.amberBg
            default: Palette.action
            }
        }

        /// Reduce Transparency: the glass levels become opaque fills, each pair measured by the contrast tests.
        private var solidFill: Color {
            switch variant {
            case .primary: Palette.action
            case .destructiveConfirm: Palette.destructiveFill
            case .attention: Palette.amberBg
            case .onHero: HeroPalette.raised
            default: Palette.surface
            }
        }

        /// A surface-colored button on the page needs its edge drawn to be seen (3:1, WCAG 1.4.11).
        private var solidBorder: Color? {
            switch variant {
            case .secondary, .destructive: Palette.fieldBorder
            default: nil
            }
        }
    }
}
