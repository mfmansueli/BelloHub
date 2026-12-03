//
//  RowWithEnd.swift
//  BelloHub
//

import SwiftUI

/// A row and the one short action at its end ("Use", "Restore", "Change"): beside the words, as drawn (1C, 7A, 11F),
/// while their longest word still fits whole there, and under them otherwise, so no word is ever broken (ROW-1). At the
/// accessibility sizes it is always under.
struct RowWithEnd<Content: View, End: View>: View {
    /// The row's title, whose words are measured.
    let title: String
    /// What leads the row (an icon tile and its gap), so the end starts under the words.
    var leadingWidth: CGFloat = 0
    @ViewBuilder let content: Content
    @ViewBuilder let end: End

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.row) {
                    content
                        .frame(idealWidth: leadingWidth + widestWord, maxWidth: .infinity, alignment: .leading)
                    end.fixedSize()
                }
                stacked
            }
        }
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            content.frame(maxWidth: .infinity, alignment: .leading)
            end.padding(.leading, dynamicTypeSize.isAccessibilitySize ? 0 : leadingWidth)
        }
    }

    private var widestWord: CGFloat {
        Typography.bodyStrong.widestWord(
            of: WordFitLayout.words(of: title), at: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
    }
}

#if DEBUG
#Preview {
    RowWithEnd(title: "Skin follow-up", leadingWidth: IconTile.side + Spacing.row) {
        ListRowContent(title: Text(verbatim: "Skin follow-up")) {
            IconTile(icon: .document, tint: .peach)
        } details: {
            Text(verbatim: "5 questions")
        }
    } end: {
        LabelBadge(text: Text(verbatim: "Use"))
    }
    .padding()
    .background(Palette.bg)
}
#endif
