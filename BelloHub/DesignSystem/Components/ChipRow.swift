//
//  ChipRow.swift
//  BelloHub
//

import SwiftUI

/// Filter chips on one line that scrolls sideways, edge to edge, so a long list or the largest text size never clips a
/// chip nor takes a second line (5D, 14B). A host that already has the gutter puts `.padding(.horizontal,
/// -Spacing.gutter)` on it.
struct ChipRow<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) { content }
                .padding(.horizontal, Spacing.gutter)
        }
    }
}

#if DEBUG
#Preview {
    ChipRow {
        ForEach(["All", "Visits", "Answers", "Check-ins", "Photos"], id: \.self) { name in
            Button { } label: { Text(verbatim: name) }.buttonStyle(.belloChip(selected: name == "All"))
        }
    }
}
#endif
