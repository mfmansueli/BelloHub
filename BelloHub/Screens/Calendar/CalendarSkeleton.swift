//
//  CalendarSkeleton.swift
//  BelloHub
//

import SwiftUI

/// A page of the calendar whose visits have not arrived yet: three quiet blocks, one VoiceOver element that says it
/// is loading. A swipe rarely shows it, because the weeks on each side are read with the one shown.
struct CalendarSkeleton: View {
    var body: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 72, cornerRadius: Radius.control)
            Skeleton(height: 72, cornerRadius: Radius.control)
            Skeleton(height: 72, cornerRadius: Radius.control)
        }
        .padding(Spacing.gutter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("calendar.loading")
    }
}
