//
//  SegmentGrid.swift
//  BelloHub
//

import SwiftUI

/// The same two to four options as a segmented control, in equal cells on a sunken track: what `SegmentedChoiceRow`
/// shows when a word would not fit its system segment whole (D136: always one row, as in the prototype; it replaces
/// D124's two rows). Unlike the system control its words follow Dynamic Type; the row caps their size where every
/// option fits whole on one line (`SegmentedChoiceForm.textSizes(upTo:)`), and past that the Large Content Viewer
/// shows the option under her finger large, as the system tab bar and segmented control do. At the smallest size a
/// word still too long shrinks a little rather than wrap or cut. The chosen cell carries the selection fill with a
/// ring in its ink (the chip's selected look, 3:1 by the ring) and a check under Differentiate Without Color.
/// VoiceOver reads the row as one adjustable control, its name and the chosen option ("Sections, Photos"), swiping
/// up or down to change it, as it reads the system segments. Custom because the system segmented control keeps 13 pt
/// words at every text size.
struct SegmentGrid<Value: Hashable>: View {
    /// What VoiceOver calls the control.
    let accessibilityTitle: String
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    let columns: Int
    /// On the one accessibility element of the grid.
    let identifier: String
    /// Lets an option of several words wrap between them, never inside one: the row's fallback when even the smallest
    /// size cannot hold every option on one line ("Fachperson im Gesundheitswesen"). Its ideal width is then the
    /// widest word (`WordFitLayout`).
    var wrapsBetweenWords = false

    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor

    private static var cellRadius: CGFloat { Radius.control - Spacing.xxs }
    /// How far a word may shrink at the smallest text size before it would be cut.
    private static var lastResortScale: CGFloat { 0.75 }

    var body: some View {
        SegmentGridLayout(columns: columns, spacing: Spacing.xxs) {
            ForEach(options, id: \.self) { option in
                cell(option)
            }
        }
        .padding(Spacing.xxs)
        .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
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
                // Its ideal width is the whole option on one line, which `SegmentGridLayout` gives every cell: no
                // hidden copies to measure (a snapshot would read them as drawn under the centered word).
                if wrapsBetweenWords {
                    WordFitLayout {
                        Text(verbatim: text)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(Array(WordFitLayout.words(of: text).enumerated()), id: \.offset) { _, word in
                            Text(verbatim: word).hidden().accessibilityHidden(true)
                        }
                    }
                } else {
                    // One line (D136): at the smallest size a word too long shrinks rather than wraps.
                    Text(verbatim: text)
                        .lineLimit(1)
                        .minimumScaleFactor(Self.lastResortScale)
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
