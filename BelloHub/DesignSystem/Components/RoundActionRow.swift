//
//  RoundActionRow.swift
//  BelloHub
//

import SwiftUI

/// The round actions of a cover (D161): up to four, always in the same order, the next step in orange. Each is one
/// element with its word, 54 pt round and 44 pt or more to touch. Long words (`RoundAction.words`) go on two or three
/// lines under their circle. At the accessibility sizes, and wherever a whole word is wider than its place, the icon
/// sits beside the words, one action per line.
struct RoundActionRow: View {
    let actions: [RoundAction]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    static let side: CGFloat = 54
    /// Two actions (no phone) stay together in the middle instead of at the ends of the screen.
    static let pairWidth: CGFloat = 220

    /// Words under their circles still fit four in a row up to here.
    private var isListed: Bool { dynamicTypeSize >= .xxxLarge }

    var body: some View {
        if isListed {
            list
        } else {
            ViewThatFits(in: .horizontal) {
                row
                list
            }
        }
    }

    private var row: some View {
        FittingRow(spacing: Spacing.sm, fillsWidth: true) {
            ForEach(actions) { action in
                button(action) {
                    VStack(spacing: Spacing.sm) {
                        circle(action)
                        word(action)
                    }
                    // From the top: a word on two lines leaves its neighbors' circles in line with its own.
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: actions.count < 3 ? Self.pairWidth : .infinity)
        .frame(maxWidth: .infinity)
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(actions) { action in
                button(action) {
                    HStack(spacing: Spacing.row) {
                        circle(action)
                        action.title
                            .font(Typography.bodyStrong)
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func word(_ action: RoundAction) -> some View {
        if let words = action.words {
            WordFitLayout {
                Text(verbatim: words)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                ForEach(Array(WordFitLayout.words(of: words).enumerated()), id: \.offset) { _, word in
                    Text(verbatim: word).font(Typography.footnote).fixedSize().hidden()
                }
            }
        } else {
            action.title
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
        }
    }

    private func button(_ action: RoundAction, @ViewBuilder label: () -> some View) -> some View {
        Button(action: action.perform) {
            label().contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .disabled(action.isDisabled)
        .accessibilityLabel(action.title)
        .accessibilityHint(action.hint ?? Text(verbatim: ""))
        .accessibilityIdentifier(action.id)
    }

    private func circle(_ action: RoundAction) -> some View {
        Image(icon: action.icon)
            .iconFont(20, weight: .medium)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(action.isMain ? Palette.onAction : Palette.ink)
            .frame(width: Self.side, height: Self.side)
            .background(action.isMain ? Palette.action : Palette.roundFill, in: Circle())
            .overlay { Circle().strokeBorder(action.isMain ? .clear : Palette.roundEdge, lineWidth: 1) }
    }
}

#if DEBUG
#Preview {
    RoundActionRow(actions: [
        RoundAction(id: "a", icon: .calendar, title: Text(verbatim: "Book")) {},
        RoundAction(id: "b", icon: .register, title: Text(verbatim: "Register"), isMain: true) {},
        RoundAction(id: "c", icon: .chat, title: Text(verbatim: "Message")) {},
        RoundAction(id: "d", icon: .phone, title: Text(verbatim: "Call")) {}
    ])
    .padding()
    .background(MistBackdrop())
}
#endif
