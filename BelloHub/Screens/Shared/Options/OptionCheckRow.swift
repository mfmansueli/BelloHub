//
//  OptionCheckRow.swift
//  BelloHub
//

import SwiftUI

/// One option of a list with a check (D163, R3): its words, bold with the check when chosen, over a hairline. One
/// button as tall as a finger asks for (the glove size in the treatment flow), and one element for VoiceOver.
struct OptionCheckRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isOnMist) private var isOnMist
    @Environment(\.motionPolicy) private var policy

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                Text(verbatim: title)
                    .font(isOn ? Typography.bodyStrong : Typography.body)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .check)
                    .iconFont(16, weight: .semibold)
                    .foregroundStyle(isOnMist ? Palette.roseDeepText : Palette.accent)
                    .opacity(isOn ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Self.minHeight(controlSize), alignment: .leading)
            .contentShape(Rectangle())
            .animation(MotionChange.animation(.fade, policy: policy), value: isOn)
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    static func minHeight(_ size: ControlSize) -> CGFloat {
        size >= .large ? Spacing.gloveTarget : Spacing.touchTarget
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        OptionCheckRow(title: "Dry", isOn: true) {}
        OptionCheckRow(title: "Oily", isOn: false) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
