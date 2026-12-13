//
//  SkeletonList.swift
//  BelloHub
//

import SwiftUI

/// A list while it loads (D276), extracted from Services: a few rows of `Skeleton` the height of the real rows, on
/// the row surface, inside a native `List` section. Stands still with Reduce Motion (`Skeleton`'s own rule).
struct SkeletonList: View {
    var rows = 3
    var rowHeight: CGFloat = 72

    var body: some View {
        Section {
            ForEach(0..<rows, id: \.self) { _ in
                Skeleton(height: rowHeight).listRowBackground(Palette.surface)
            }
        }
    }
}
