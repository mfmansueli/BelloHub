//
//  PlanIncludedSheet.swift
//  BelloHub
//

import SwiftUI

/// What Pro includes, from her member card (D178): every feature on one line with the confirmed-green check. Both
/// periods include the same (D33).
struct PlanIncludedSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.row) {
                    ForEach(PlanPresentation.features, id: \.key) { feature in
                        HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                            Image(icon: .check).foregroundStyle(Palette.sageText).accessibilityHidden(true)
                            Text(feature).font(Typography.body).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.gutter)
            }
            .navigationTitle(Text("plan.included.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("plan.included.closeButton")
                }
            }
        }
        .presentationDetents([.medium, .large])
        .accessibilityIdentifier("plan.included")
    }
}

#if DEBUG
#Preview {
    PlanIncludedSheet()
}
#endif
