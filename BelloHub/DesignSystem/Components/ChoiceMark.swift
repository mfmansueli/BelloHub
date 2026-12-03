//
//  ChoiceMark.swift
//  BelloHub
//

import SwiftUI

/// The mark before a choice: a circle where one of several is chosen (a thick ring in the selection ink once chosen) or
/// a square where any may be (filled, with its check). Drawn here because iOS has neither control, and drawn as the
/// client's page draws them. Decorative: the row says whether it is chosen. The change fades with the Motion tokens.
struct ChoiceMark: View {
    enum Kind: Sendable {
        case one
        case any
    }

    let kind: Kind
    let isOn: Bool
    var size: CGFloat = 20

    @Environment(\.motionPolicy) private var policy
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    private static let border: CGFloat = 2
    /// The chosen circle's ring, for every 20 pt of the mark.
    private static let ringShare: CGFloat = 0.3

    var body: some View {
        mark
            .frame(width: side, height: side)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isOn)
            .accessibilityHidden(true)
    }

    private var side: CGFloat { size * scale }

    @ViewBuilder
    private var mark: some View {
        switch kind {
        case .one:
            Circle().strokeBorder(
                isOn ? Palette.selectionInk : Palette.fieldBorder, lineWidth: isOn ? side * Self.ringShare : Self.border
            )
        case .any:
            let box = RoundedRectangle(cornerRadius: Radius.tickBox, style: .continuous)
            box.fill(isOn ? Palette.selectionInk : .clear)
                .overlay { box.strokeBorder(Palette.fieldBorder, lineWidth: Self.border).opacity(isOn ? 0 : 1) }
                .overlay {
                    Image(icon: .check)
                        .scaledIconFont(side * 0.6, weight: .heavy)
                        .foregroundStyle(Palette.surface)
                        .opacity(isOn ? 1 : 0)
                }
        }
    }
}

#if DEBUG
#Preview {
    HStack(spacing: Spacing.md) {
        ChoiceMark(kind: .one, isOn: false)
        ChoiceMark(kind: .one, isOn: true)
        ChoiceMark(kind: .any, isOn: false)
        ChoiceMark(kind: .any, isOn: true)
    }
    .padding()
    .background(Palette.surface)
}
#endif
