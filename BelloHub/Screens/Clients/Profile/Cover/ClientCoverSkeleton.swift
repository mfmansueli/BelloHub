//
//  ClientCoverSkeleton.swift
//  BelloHub
//

import SwiftUI

/// The record while it loads (S1): the cover's shapes, the four round actions and the first lines.
struct ClientCoverSkeleton: View {
    var body: some View {
        VStack(spacing: Spacing.lg) {
            VStack(spacing: Spacing.row) {
                Skeleton(height: 34).frame(width: 200)
                Skeleton(height: 16).frame(width: 150)
            }
            .padding(.top, CoverPalette.rise)
            HStack(spacing: Spacing.lg) {
                ForEach(0..<4, id: \.self) { _ in
                    Skeleton(height: RoundActionRow.side, cornerRadius: RoundActionRow.side / 2)
                        .frame(width: RoundActionRow.side)
                }
            }
            Skeleton(height: 34)
            ForEach(0..<3, id: \.self) { _ in Skeleton(height: 56) }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.gutter)
        .frame(maxWidth: .infinity)
        .background { MistBackdrop() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("clientProfile.loading"))
        .accessibilityIdentifier("clientProfile.loading")
    }
}

#if DEBUG
#Preview {
    ClientCoverSkeleton()
}
#endif
