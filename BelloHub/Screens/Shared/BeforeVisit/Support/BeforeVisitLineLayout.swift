//
//  BeforeVisitLineLayout.swift
//  BelloHub
//

import SwiftUI

/// How a line of "Before you start" sits beside its icon, for every row of the card (the checks, "Up to date", the
/// reminder, the photos). At the accessibility sizes the icon goes over the words and the steps take the whole width,
/// as on Home's summary: beside the icon a long word ("Anamnesebogen", "memerlukannya") would break inside itself.
@MainActor
enum BeforeVisitLineLayout {
    static func line(_ size: DynamicTypeSize) -> AnyLayout {
        size.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
    }

    /// The steps start under the words, past the icon's column; at the accessibility sizes there is no column.
    static func stepsInset(_ size: DynamicTypeSize) -> CGFloat {
        size.isAccessibilitySize ? 0 : IconTile.side + Spacing.row
    }
}
