//
//  FormReviewResults.swift
//  BelloHub
//

import SwiftUI

/// The result first, then the two details behind it: where the points come from and what changed since the answer
/// before, or why there is nothing to compare.
struct FormReviewResults: View {
    let content: FormReviewContent
    let gap: FormComparisonGap?
    let firstName: String
    let open: (FormReviewSheet) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            ForEach(content.results) { result in
                FormResultCard(result: result, showsName: content.showsIndicatorNames)
            }
            ListCard {
                if !content.results.isEmpty {
                    row(
                        icon: .list, title: "formReview.points.row", detail: countedText,
                        identifier: "formReview.pointsRow"
                    ) { open(.points) }
                }
                comparisonRow
            }
        }
        .padding(.top, Spacing.lg)
    }

    @ViewBuilder
    private var comparisonRow: some View {
        if let comparison = content.comparison {
            row(
                icon: .compare, title: "formReview.compare.title",
                detail: FormsWording.comparisonSummary(comparison, locale: locale), identifier: "formReview.compareRow"
            ) { open(.comparison) }
        } else if let gap {
            ListRowContent(title: Text("formReview.compare.title")) {
                IconTile(icon: .compare, tint: .neutral)
            } details: {
                Text(spoken: words(for: gap), locale: locale)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formReview.compareGap")
        }
    }

    private func row(
        icon: Icon, title: LocalizedStringKey, detail: String, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ListRowContent(title: Text(title), accessories: [.chevron]) {
                IconTile(icon: icon, tint: .neutral)
            } details: {
                Text(verbatim: detail)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier(identifier)
    }

    /// How many answers added points, in any indicator.
    private var countedText: String {
        let count = Set(content.results.flatMap { $0.counted.map(\.id) }).count
        return LocalizedStringResource("formReview.points.count", defaultValue: "\(count) answers counted")
            .resolved(in: locale)
    }

    private func words(for gap: FormComparisonGap) -> String {
        switch gap {
        case .firstAnswer:
            LocalizedStringResource(
                "formReview.compare.first",
                defaultValue: "This is \(firstName)'s first answer. The next one can be compared."
            ).resolved(in: locale)
        case .otherQuestions:
            LocalizedStringResource("formReview.compare.otherQuestions").resolved(in: locale)
        }
    }
}
