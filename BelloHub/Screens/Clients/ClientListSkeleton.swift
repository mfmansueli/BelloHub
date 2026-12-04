//
//  ClientListSkeleton.swift
//  BelloHub
//

import SwiftUI

/// The list of clients while it loads: as big as the rows it stands for, so nothing jumps when they come.
struct ClientListSkeleton: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<6, id: \.self) { _ in
                HStack(spacing: PersonRowMetrics.gap) {
                    Skeleton(height: PersonRowMetrics.picture, cornerRadius: PersonRowMetrics.picture / 2)
                        .frame(width: PersonRowMetrics.picture)
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Skeleton(height: 16).frame(maxWidth: 180)
                        Skeleton(height: 13).frame(maxWidth: 120)
                    }
                    Spacer(minLength: 0)
                }
                .frame(minHeight: PersonRowMetrics.minHeight)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.gutter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("clients.loading"))
        .accessibilityIdentifier("clients.loading")
    }
}

#if DEBUG
#Preview {
    ClientListSkeleton().onClientMist(nil)
}
#endif
