//
//  FormCompareSheet.swift
//  BelloHub
//

import SwiftUI

/// The answer next to the one before: the changes first, then what stayed. When the versions differ it says how much
/// of them can be compared. Numbers only: nothing says better or worse.
struct FormCompareSheet: View {
    let comparison: FormReviewContent.Comparison
    let showsIndicatorNames: Bool
    let formatters: Formatters
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                StaggeredStack(spacing: Spacing.lg) {
                    if comparison.coversWholeForm { sameVersionLine } else { partialNotice }
                    if comparison.skipsMissingVersion {
                        StatusLine(text: Text("formReview.compare.skipped"), icon: .info)
                            .accessibilityIdentifier("formReview.compare.skipped")
                    }
                    ForEach(comparison.indicators) { indicatorCards($0) }
                    if showsRangesChanged {
                        StatusLine(text: Text("formReview.compare.rangesChanged"), icon: .info)
                            .accessibilityIdentifier("formReview.compare.rangesChanged")
                    }
                    if comparison.coversWholeForm {
                        section(changedTitle, rows: comparison.changedRows)
                        section(sameTitle, rows: comparison.sameRows)
                    } else {
                        section(Text("formReview.compare.shared"), rows: comparison.rows)
                        ForEach(comparison.indicators) { wholeTotal($0) }
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("formReview.compare.sheetTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("formReview.compare.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .accessibilityIdentifier("formReview.compare")
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Top

    private var sameVersionLine: some View {
        let version = comparison.version
        let dates = [
            formatters.recentDay(comparison.date, now: Date()),
            formatters.recentDay(comparison.previousDate, now: Date(), midSentence: true)
        ]
        return Text(verbatim: [
            dates.formatted(.list(type: .and).locale(locale)),
            comparison.previousVersion == version
                ? LocalizedStringResource("formReview.compare.bothVersion", defaultValue: "both on version \(version)")
                    .resolved(in: locale)
                : FormLinkWords.version(comparison.previousVersion, locale: locale)
        ].joined(separator: " · "))
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("formReview.compare.versions")
    }

    private var partialNotice: some View {
        let previous = comparison.previousVersion
        return InlineNotice(
            style: .info,
            title: Text(partialTitle),
            message: Text(LocalizedStringResource(
                "formReview.compare.partial.why",
                defaultValue: "The previous answer used version \(previous). The rest can't be compared."
            )),
            icon: .document
        )
        .accessibilityIdentifier("formReview.compare.partial")
    }

    /// How much of both answers is compared. With every question of today's answer in it, what is left out is what the
    /// answer before had and this version no longer asks ("Only 3 of 3" said nothing).
    private var partialTitle: LocalizedStringResource {
        let shared = comparison.sharedCount
        let total = comparison.questionCount
        let removed = comparison.removedCount
        if shared == total, removed > 0 {
            return LocalizedStringResource(
                "formReview.compare.removed", defaultValue: "The previous answer had \(removed) more questions"
            )
        }
        return LocalizedStringResource(
            "formReview.compare.partial", defaultValue: "Only \(shared) of \(total) questions"
        )
    }

    // MARK: - Points

    /// The ranges show only when both answers are to the whole form.
    private var showsRangesChanged: Bool {
        comparison.coversWholeForm && comparison.indicators.contains(where: \.rangesChanged)
    }

    private func indicatorCards(_ indicator: FormReviewContent.ComparedIndicator) -> some View {
        BeforeAfterView(
            label: showsIndicatorNames ? indicator.name : nil,
            before: points(indicator.previousPoints, range: indicator.previousRange),
            after: points(indicator.points, range: indicator.range),
            beforeTitle: formatters.recentDay(comparison.previousDate, now: Date()),
            afterTitle: formatters.recentDay(comparison.date, now: Date()),
            look: .outlined
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formReview.compare.indicator.\(indicator.id.uuidString)")
    }

    /// "12 points" and, when both answers were to the whole form, her range under it.
    private func points(_ points: Int, range: String?) -> String {
        let total = LocalizedStringResource("formReview.compare.pointsOnly", defaultValue: "\(points) points")
            .resolved(in: locale)
        return [total, comparison.coversWholeForm ? range : nil].compactMap(\.self).joined(separator: "\n")
    }

    /// Only when today's answer counts more than what is compared: questions the one before did not have, or answers
    /// whose points she changed.
    @ViewBuilder
    private func wholeTotal(_ indicator: FormReviewContent.ComparedIndicator) -> some View {
        if let total = indicator.wholeTotal {
            let version = comparison.version
            Group {
                if comparison.hasNewQuestions {
                    Text(LocalizedStringResource(
                        "formReview.compare.wholeTotal",
                        defaultValue: "With the new questions in version \(version), today's total is \(total)."
                    ))
                } else {
                    Text(LocalizedStringResource(
                        "formReview.compare.wholeTotal.points",
                        defaultValue: "With the points of version \(version), today's total is \(total)."
                    ))
                }
            }
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("formReview.compare.wholeTotal")
        }
    }

    // MARK: - Answers

    private var changedTitle: Text {
        let count = comparison.changedRows.count
        return Text(LocalizedStringResource("formReview.compare.changedTitle", defaultValue: "What changed (\(count))"))
    }

    private var sameTitle: Text {
        let count = comparison.sameRows.count
        return Text(LocalizedStringResource("formReview.compare.sameTitle", defaultValue: "The same (\(count))"))
    }

    @ViewBuilder
    private func section(_ title: Text, rows: [FormReviewContent.ComparedRow]) -> some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.row) {
                SectionHeader(title: title, placement: .inline)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(rows) { FormComparedAnswerRow(row: $0) }
                }
            }
        }
    }
}
