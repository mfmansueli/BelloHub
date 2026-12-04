//
//  BackgroundChoiceTile.swift
//  BelloHub
//

import SwiftUI

/// One look of the page as a small picture with its name under it, the way iOS Settings shows Light and Dark: the two
/// background choices of Appearance (D172). Built here because a native `Picker` cannot show a picture of each option.
/// Chosen: raised (`surface`) with the selection-ink outline and the action-colored check; not chosen: flat on
/// `sunken` with an empty ring, so choosing never moves the words. The picture is decoration; the tile reads as one
/// element ("Mist, Soft colors that drift slowly, selected").
struct BackgroundChoiceTile: View {
    /// What the picture shows.
    enum Look: Sendable {
        /// The drifting mist, in the brand's colors.
        case mist
        /// The plain page in both appearances: the dark half and the light half.
        case plain
    }

    let look: Look
    let title: Text
    let detail: Text
    let isSelected: Bool
    let identifier: String
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy

    /// Tall enough to read as a small screen beside its twin, short enough to keep both tiles and their words on an
    /// iPhone SE.
    private static let pictureHeight: CGFloat = 132
    private static let markSide: CGFloat = 28

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                picture
                    .frame(maxWidth: .infinity)
                    .frame(height: Self.pictureHeight)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                            .strokeBorder(Palette.hairline, lineWidth: 1)
                    }
                    // Hidden as a whole: the mist's own test marker (`-uiMarkMist`) stays out of the tree too.
                    .accessibilityHidden(true)
                HStack(alignment: .top, spacing: Spacing.xs) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        title
                            .font(Typography.bodyStrong)
                            .foregroundStyle(Palette.ink)
                        detail
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    mark
                }
                .padding(.horizontal, Spacing.xs)
                .padding(.bottom, Spacing.xs)
            }
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(isSelected ? Palette.surface : Palette.sunken, in: shape)
            .overlay { shape.strokeBorder(Palette.selectionInk, lineWidth: 1.5).opacity(isSelected ? 1 : 0) }
            .contentShape(shape)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isSelected)
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    /// How the tiles sit together: side by side as in iOS Settings, one over the other from the largest standard text
    /// size, where half a screen cuts long words (German "Dunkelmodus" at xxxLarge,
    /// `BackgroundChoiceTileSnapshotTests`). Give it `.fixedSize(horizontal: false, vertical: true)` so both tiles are
    /// as tall as the taller one.
    static func layout(for size: DynamicTypeSize) -> AnyLayout {
        size >= .xxxLarge
            ? AnyLayout(VStackLayout(spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.sm))
    }

    // MARK: - Picture

    @ViewBuilder
    private var picture: some View {
        switch look {
        case .mist:
            // The real mist, whatever the app's own page is: the picture shows what she would choose.
            lines.background { MistBackdrop().environment(\.allowsMist, true) }
        case .plain:
            // Dark on one half, light on the other: "black in dark mode, white in light".
            screen(.dark).overlay {
                screen(.light).mask { HStack(spacing: 0) { Color.clear; Rectangle() } }
            }
        }
    }

    private func screen(_ scheme: ColorScheme) -> some View {
        lines.background(Palette.bg).environment(\.colorScheme, scheme)
    }

    /// Three lines of words, as a screen's title and text would sit on it.
    private var lines: some View {
        VStack(alignment: .leading, spacing: Spacing.sm + Spacing.xs) {
            line(width: 70, color: Palette.ink)
            line(width: 96, color: Palette.ink3)
            line(width: 56, color: Palette.ink3)
        }
        .padding(Spacing.row)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func line(width: CGFloat, color: Color) -> some View {
        Capsule().fill(color).frame(width: width, height: 9)
    }

    // MARK: - Parts

    /// The check while chosen and an empty ring otherwise, in the same place.
    private var mark: some View {
        ZStack {
            Circle().strokeBorder(Palette.fieldBorder, lineWidth: 1.5).opacity(isSelected ? 0 : 1)
            Image(icon: .check)
                .iconFont(13, weight: .bold)
                .foregroundStyle(Palette.onAction)
                .iconFrame(Self.markSide)
                .background(Palette.action, in: Circle())
                .scaleEffect(isSelected || !policy.allowsMovement ? 1 : 0.6)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: Self.markSide, height: Self.markSide)
        .accessibilityHidden(true)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tileSmall, style: .continuous)
    }
}

#if DEBUG
#Preview {
    HStack(alignment: .top, spacing: Spacing.sm) {
        BackgroundChoiceTile(
            look: .mist, title: Text(verbatim: "Mist"), detail: Text(verbatim: "Soft colors that drift slowly"),
            isSelected: true, identifier: "mist"
        ) {}
        BackgroundChoiceTile(
            look: .plain, title: Text(verbatim: "Plain"), detail: Text(verbatim: "Black in dark mode, white in light"),
            isSelected: false, identifier: "plain"
        ) {}
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .background(Palette.bg)
}
#endif
