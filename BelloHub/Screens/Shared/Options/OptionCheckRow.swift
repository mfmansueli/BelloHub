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
    /// The color of the option (a tag's), before its words.
    var dot: TagColor?
    let action: () -> Void

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isOnMist) private var isOnMist
    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight

    var body: some View {
        Button(action: action) {
            // The check is beside the words while their longest word fits whole there, and under them otherwise:
            // beside it German "Übernehmen" broke at a large text size.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.row) {
                    mark
                    words.frame(idealWidth: widestWord, maxWidth: .infinity, alignment: .leading)
                    check.opacity(isOn ? 1 : 0)
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.row) {
                        mark
                        words.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if isOn { check.frame(maxWidth: .infinity, alignment: .trailing) }
                }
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

    @ViewBuilder
    private var mark: some View {
        if let dot { TagDot(color: dot) }
    }

    private var words: some View {
        Text(verbatim: title)
            .font(isOn ? Typography.bodyStrong : Typography.body)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var check: some View {
        Image(icon: .check)
            .iconFont(16, weight: .semibold)
            .foregroundStyle(isOnMist ? Palette.roseDeepText : Palette.accent)
            .accessibilityHidden(true)
    }

    /// Always in the chosen weight, the wider one, so choosing an option never moves its check.
    private var widestWord: CGFloat {
        Typography.bodyStrong.widestWord(
            of: WordFitLayout.words(of: title), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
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
        OptionCheckRow(title: "Peach", isOn: true, dot: .peach) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
