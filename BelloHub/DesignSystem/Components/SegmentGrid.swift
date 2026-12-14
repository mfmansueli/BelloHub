//
//  SegmentGrid.swift
//  BelloHub
//

import SwiftUI

/// Two to four options as a segmented control, in equal cells on a sunken track: the one segmented control of the app
/// (`SegmentedChoiceRow`, D136: always one row; D187: always this one, never the system's). Unlike the system control
/// its words follow Dynamic Type; the row caps their size where every
/// option fits whole on one line (`SegmentedChoiceForm.textSizes(upTo:)`), and past that the Large Content Viewer shows
/// the option under her finger large, as the system tab bar and segmented control do. When no size holds them on one
/// line, the last resort wraps a phrase between words and a word still too long shrinks a little, never cut. The chosen
/// cell carries the selection fill with a ring in its ink (the chip's selected look, 3:1 by the ring) and a check under
/// Differentiate Without Color. VoiceOver reads the row as one adjustable control, its name and the chosen option
/// ("Sections, Photos"), swiping up or down to change it, as it reads the system segments. Custom because the system
/// segmented control keeps 13 pt words at every text size and is always a capsule; the owner wants the rounded square
/// track everywhere (D187, owner 2026-12-05: it matches the cards' corners and gives the words more room).
struct SegmentGrid<Value: Hashable>: View {
    /// What VoiceOver calls the control.
    let accessibilityTitle: String
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    let columns: Int
    /// On the one accessibility element of the grid.
    let identifier: String
    /// Lets an option of several words take two lines, breaking between them: the row's last resort when no
    /// size can hold every option on one line ("Fachperson im Gesundheitswesen"). No hidden word copies
    /// to measure: a snapshot reads them as words drawn over the visible ones.
    var wrapsBetweenWords = false

    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor
    @Environment(\.controlSize) private var controlSize
    @Environment(\.motionPolicy) private var policy
    /// The one thumb, which slides from the old option to the new as the system's does.
    @Namespace private var track
    private static var thumbID: String { "thumb" }

    /// The system control's track height and the thumb's inset in it (iOS 26, measured).
    static var trackHeight: CGFloat { 32 }
    static var thumbInset: CGFloat { Spacing.xxs }
    /// Above and below the track, so each cell answers in 44 pt (56 pt at the glove size of the treatment flow,
    /// `.controlSize(.large)`) while the track keeps the system's 32.
    private var reach: CGFloat {
        (Spacing.target(for: controlSize) - Self.trackHeight) / 2
    }
    /// How far a word may shrink at the smallest text size before it would be cut.
    private static var lastResortScale: CGFloat { 0.75 }

    var body: some View {
        SegmentGridLayout(columns: columns, spacing: 0) {
            ForEach(options, id: \.self) { option in
                cell(option)
            }
        }
        .padding(.horizontal, Self.thumbInset)
        .background {
            RoundedRectangle(cornerRadius: Radius.segment, style: .continuous)
                .fill(SegmentPalette.track)
                .padding(.vertical, reach)
        }
        .animation(MotionChange.animation(.settle, policy: policy), value: selection)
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
                // Only an option of several words takes a second line: a single word breaking would read "Dokument|e".
                if wrapsBetweenWords, text.contains(" ") {
                    Text(verbatim: text)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(Self.lastResortScale)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    // One line (D136): a word too long shrinks a little rather than wraps.
                    Text(verbatim: text)
                        .lineLimit(1)
                        .minimumScaleFactor(Self.lastResortScale)
                }
            }
            .font(selected ? Typography.segmentLabelChosen : Typography.segmentLabel)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            // The whole height the row gives every cell, so a chosen option of one line beside one of two keeps the
            // thumb as tall as the track (FD-45: "Sobre a cliente" beside "Depois do / atendimento").
            .frame(maxWidth: .infinity, minHeight: Self.trackHeight - 2 * Self.thumbInset, maxHeight: .infinity)
            .background { if selected { thumb.matchedGeometryEffect(id: Self.thumbID, in: track) } }
            .padding(.vertical, reach + Self.thumbInset)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityShowsLargeContentViewer {
            Text(verbatim: text)
        }
    }

    /// The thumb: a rounded square inside the track (white with a soft shadow in light mode), at the concentric radius.
    /// No ring: the chosen option is also told by its heavier word, VoiceOver's value and, under Differentiate Without
    /// Color, the check (D139c).
    private var thumb: some View {
        RoundedRectangle(
            cornerRadius: Radius.concentric(outer: Radius.segment, inset: Self.thumbInset), style: .continuous
        )
            .fill(SegmentPalette.thumb)
            .shadow(color: SegmentPalette.thumbShadow, radius: 2, y: 1)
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
