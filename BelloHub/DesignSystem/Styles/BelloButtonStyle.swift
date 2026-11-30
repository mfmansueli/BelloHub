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
///    text only in `roseText`, for light actions (See all, Skip, Not now, links).
/// 4. **Destructive**: `.belloDestructive` is neutral glass with the red label for the first step (the button that
///    opens the confirmation); `.belloDestructiveConfirm` is the prominent red glass of the final confirmation only.
///
/// Tiles (`.belloPrimaryTile`, `.belloSecondaryTile`, `.belloOnHeroTile`) are the primary, secondary and on-hero
/// levels drawn as equal rounded tiles with the icon over the words (`TileLabel`), for two actions side by side in a
/// `FittingRow` (Home's two starts, the next visit's actions; HOME-2, D123).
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
        /// Filter chip. `selected` gives it the selection fill, label and ring.
        case chip(selected: Bool)
        /// The primary level as a tile: prominent glass in `Palette.action`, the icon over a label of one or two lines.
        case primaryTile
        /// The secondary level as a tile: neutral glass, ink label.
        case secondaryTile
        /// The on-hero level as a tile: dark neutral glass, hero ink label.
        case onHeroTile

        /// Drawn as a tile: a rounded rectangle that takes the height its row offers, the label centered in it.
        var isTile: Bool {
            self == .primaryTile || self == .secondaryTile || self == .onHeroTile
        }
    }

    var variant: Variant = .primary

    /// The height of a one-line glass level at the regular size (52 pt): the primary capsule, and the Sign in with
    /// Apple capsule beside it (`AppleSignInButton`), so the two read as one hierarchy (D114). Measured by
    /// `AppleSignInButtonTests`.
    static let standardHeight: CGFloat = Spacing.touchTarget + Spacing.sm

    func makeBody(configuration: Configuration) -> some View {
        StyledButton(configuration: configuration, variant: variant)
    }
}

extension PrimitiveButtonStyle where Self == BelloButtonStyle {
    static var belloPrimary: BelloButtonStyle { BelloButtonStyle(variant: .primary) }
    static var belloSecondary: BelloButtonStyle { BelloButtonStyle(variant: .secondary) }
    static var belloTertiary: BelloButtonStyle { BelloButtonStyle(variant: .tertiary) }
    static var belloLink: BelloButtonStyle { BelloButtonStyle(variant: .link) }
    static var belloOnHero: BelloButtonStyle { BelloButtonStyle(variant: .onHero) }
    static var belloDestructive: BelloButtonStyle { BelloButtonStyle(variant: .destructive) }
    static var belloDestructiveConfirm: BelloButtonStyle { BelloButtonStyle(variant: .destructiveConfirm) }
    static func belloChip(selected: Bool) -> BelloButtonStyle { BelloButtonStyle(variant: .chip(selected: selected)) }
    static var belloPrimaryTile: BelloButtonStyle { BelloButtonStyle(variant: .primaryTile) }
    static var belloSecondaryTile: BelloButtonStyle { BelloButtonStyle(variant: .secondaryTile) }
    static var belloOnHeroTile: BelloButtonStyle { BelloButtonStyle(variant: .onHeroTile) }
}

// MARK: - Styled button

extension BelloButtonStyle {
    /// The button a variant draws. A view, not the style itself, so it can read the environment and keep the tap count
    /// the haptic follows.
    struct StyledButton: View {
        let configuration: Configuration
        let variant: Variant

        @State private var taps = 0
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.controlSize) private var controlSize
        @Environment(\.reducesTransparency) private var reduceTransparency
        @Environment(\.belloButtonLoading) private var isLoading
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        var body: some View {
            switch variant {
            case .chip(let selected):
                Button(role: configuration.role, action: tap) { configuration.label }
                    .buttonStyle(ChipStyle(selected: selected))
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
                button.buttonStyle(SolidStyle(fill: solidFill, border: solidBorder, isTile: variant.isTile))
            } else if isProminent {
                button.buttonStyle(.glassProminent).tint(prominentTint)
            } else if variant == .onHero || variant == .onHeroTile {
                // Glass takes its look from what is behind it and from the appearance; the hero is dark in both
                // appearances, so the glass is kept dark too and the white hero ink stays readable on it.
                button.buttonStyle(.glass).environment(\.colorScheme, .dark)
            } else {
                button.buttonStyle(.glass)
            }
        }

        /// The label every level shares: full width, centered, wrapping instead of truncating at the large text sizes,
        /// the level's measured color, and a spinner over it while the action runs (the words stay for VoiceOver).
        private var label: some View {
            configuration.label
                .font(font)
                .foregroundStyle(isLoading ? AnyShapeStyle(.clear) : AnyShapeStyle(foreground))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(
                    minWidth: minLabelWidth, maxWidth: variant == .link ? nil : .infinity, minHeight: minLabelHeight,
                    // A tile takes the height its row offers (`FittingRow` proposes it), so a pair stays equal when
                    // one label takes two lines.
                    maxHeight: variant.isTile ? .infinity : nil
                )
                // The system's extra-large glass is 52 pt with one line; 2 pt more on each side reach the 56 pt glove
                // size of the treatment flow (measured by `BelloButtonStyleTests`).
                .padding(.vertical, isGloveGlass ? Spacing.xxs : 0)
                .padding(.vertical, variant.isTile ? Spacing.sm : 0)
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
            if variant.isTile { return .roundedRectangle(radius: Radius.tile) }
            return dynamicTypeSize.isAccessibilitySize ? .roundedRectangle(radius: Radius.card) : .capsule
        }

        /// The glass keeps a capsule's side inset (about 34 pt) even with the rounded rectangle; at the accessibility
        /// sizes the label takes 16 pt of it back on each side, which the long words above need, and still clears the
        /// corners. A tile is a rounded rectangle at every size, so it always takes them back: a half-width tile needs
        /// the room for a word such as "appuntamento" at the larger text sizes.
        private var labelOutset: CGFloat {
            let isGlassLevel = variant != .tertiary && variant != .link
            let takesInsetBack = dynamicTypeSize.isAccessibilitySize || variant.isTile
            return isGlassLevel && !reduceTransparency && takesInsetBack ? -Spacing.md : 0
        }

        private var isGloveGlass: Bool {
            controlSize >= .large && variant != .tertiary && variant != .link
        }

        private var isProminent: Bool {
            variant == .primary || variant == .primaryTile || variant == .destructiveConfirm
        }

        /// The tertiary text button keeps the 56 pt row it always had under a primary; the glass levels get their
        /// height from the system's `.large` / `.extraLarge` sizes (`BelloButtonStyleTests` measures 44 pt and up,
        /// 56 pt and up for the glove size).
        private var minLabelHeight: CGFloat? {
            switch variant {
            case .tertiary: Spacing.gloveTarget
            // A link in the treatment flow keeps the glove size of every control there.
            case .link: controlSize >= .large ? Spacing.gloveTarget : Spacing.touchTarget
            default: nil
            }
        }

        private var minLabelWidth: CGFloat? {
            variant == .link ? Spacing.touchTarget : nil
        }

        private var font: TypographyToken {
            switch variant {
            // A tile's words sit under its icon in half the width: one step smaller than a full-width button's.
            case .tertiary, .primaryTile, .secondaryTile, .onHeroTile: Typography.calloutStrong
            case .link: Typography.metaStrong
            default: Typography.bodyStrong
            }
        }

        // MARK: - Colors

        private var foreground: Color {
            switch variant {
            case .primary, .primaryTile: Palette.onAction
            case .secondary, .secondaryTile, .chip: Palette.ink
            case .tertiary, .link: Palette.roseText
            case .onHero, .onHeroTile: HeroPalette.ink
            case .destructive: Palette.coralText
            case .destructiveConfirm: Palette.onDestructive
            }
        }

        private var prominentTint: Color {
            variant == .destructiveConfirm ? Palette.destructiveFill : Palette.action
        }

        /// Reduce Transparency: the glass levels become opaque fills, each pair measured by the contrast tests.
        private var solidFill: Color {
            switch variant {
            case .primary, .primaryTile: Palette.action
            case .destructiveConfirm: Palette.destructiveFill
            case .onHero, .onHeroTile: HeroPalette.raised
            default: Palette.surface
            }
        }

        /// A surface-colored button on the page needs its edge drawn to be seen (3:1, WCAG 1.4.11).
        private var solidBorder: Color? {
            switch variant {
            case .secondary, .secondaryTile, .destructive: Palette.fieldBorder
            default: nil
            }
        }
    }
}
