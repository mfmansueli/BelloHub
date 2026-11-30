//
//  SegmentGrid.swift
//  BelloHub
//

import SwiftUI

/// The same two to four options as a segmented control, in equal cells on a sunken track that may take two rows
/// (SEG-2, D124): what `SegmentedChoiceRow` shows when a word would not fit its system segment whole, so a switch never
/// hides its options in a menu while two rows can hold them (owner, 2026-11-30: the record's four sections became a
/// menu at a larger text size). Unlike the system control its words follow Dynamic Type and wrap between words, never
/// inside one (`WordFitLayout`), up to AX1 (`largestTextSize`): past it the words hold their size and the Large
/// Content Viewer shows the option under her finger large, as the system tab bar and segmented control do, because at
/// AX3 (36 pt) "Informações" or "Informationen" no longer fits half of any iPhone and the switch would fall back to
/// the menu the owner rejected. The chosen cell carries the selection fill with a ring in its ink (the chip's
/// selected look, 3:1 by the ring) and a check under Differentiate Without Color. VoiceOver reads the grid as one
/// adjustable control, its name and the chosen option ("Sections, Photos"), swiping up or down to change it, as it
/// reads the system segments. Custom because the system segmented control has one row and 13 pt words only.
struct SegmentGrid<Value: Hashable>: View {
    /// What VoiceOver calls the control.
    let accessibilityTitle: String
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    let columns: Int
    /// On the one accessibility element of the grid.
    let identifier: String

    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor

    private static var cellRadius: CGFloat { Radius.control - Spacing.xxs }

    /// The largest text size the cells' words take (D124a); larger sizes keep it, with the Large Content Viewer.
    static var largestTextSize: DynamicTypeSize { .accessibility1 }

    var body: some View {
        SegmentGridLayout(columns: columns, spacing: Spacing.xxs) {
            ForEach(options, id: \.self) { option in
                cell(option)
            }
        }
        .padding(Spacing.xxs)
        .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .dynamicTypeSize(...Self.largestTextSize)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: accessibilityTitle))
        .accessibilityValue(Text(verbatim: label(selection)))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(by: 1)
            case .decrement: step(by: -1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Cells

    private func cell(_ option: Value) -> some View {
        let selected = option == selection
        let text = label(option)
        return Button {
            selection = option
        } label: {
            HStack(spacing: Spacing.xs) {
                if selected, differentiatesWithoutColor {
                    Image(icon: .check).accessibilityHidden(true)
                }
                WordFitLayout(parksWords: true) {
                    Text(verbatim: text)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                    ForEach(WordFitLayout.words(of: text), id: \.self) { word in
                        Text(verbatim: word).hidden()
                    }
                }
            }
            .font(Typography.metaStrong)
            .foregroundStyle(selected ? Palette.selectionInk : Palette.ink)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .background { if selected { selectedCell } }
            .contentShape(RoundedRectangle(cornerRadius: Self.cellRadius, style: .continuous))
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityShowsLargeContentViewer {
            Text(verbatim: text)
        }
    }

    private var selectedCell: some View {
        let shape = RoundedRectangle(cornerRadius: Self.cellRadius, style: .continuous)
        // Why a ring: the selection fill is only about 1.2:1 against the sunken track, so the 1.5 pt ring in the
        // label's ink is what makes the chosen cell perceivable (WCAG 1.4.11), as on a selected chip.
        return shape.fill(Palette.selectionFill).overlay { shape.strokeBorder(Palette.selectionInk, lineWidth: 1.5) }
    }

    // MARK: - VoiceOver

    /// Swiping up or down moves to the next or previous option and stops at the ends, as the system segments do.
    private func step(by offset: Int) {
        guard !options.isEmpty else { return }
        guard let current = options.firstIndex(of: selection) else {
            selection = offset > 0 ? options[0] : options[options.count - 1]
            return
        }
        let next = current + offset
        guard options.indices.contains(next) else { return }
        selection = options[next]
    }
}
