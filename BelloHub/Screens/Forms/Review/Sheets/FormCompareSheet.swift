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
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if comparison.coversWholeForm { sameVersionLine } else { partialNotice }
                    ForEach(comparison.indicators) { indicatorCards($0) }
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
        return Text(verbatim: [
            formatters.recentDate(comparison.previousDate, now: Date()),
            comparison.previousVersion == version
                ? LocalizedStringResource("formReview.compare.bothVersion", defaultValue: "Both on version \(version)")
                    .resolved(in: locale)
                : versionText(comparison.previousVersion)
        ].joined(separator: " · "))
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("formReview.compare.versions")
    }

    private var partialNotice: some View {
        let shared = comparison.sharedCount
        let total = comparison.questionCount
        let previous = comparison.previousVersion
        return InlineNotice(
            style: .info,
            title: Text(LocalizedStringResource(
                "formReview.compare.partial", defaultValue: "Only \(shared) of \(total) questions"
            )),
            message: Text(LocalizedStringResource(
                "formReview.compare.partial.why",
                defaultValue: "The previous answer used version \(previous). The rest can't be compared."
            ))
        )
        .accessibilityIdentifier("formReview.compare.partial")
    }

    // MARK: - Points

    private func indicatorCards(_ indicator: FormReviewContent.ComparedIndicator) -> some View {
        BeforeAfterView(
            label: showsIndicatorNames ? indicator.name : nil,
            before: points(indicator.previousPoints, range: indicator.previousRange),
            after: points(indicator.points, range: indicator.range),
            beforeTitle: formatters.recentDate(comparison.previousDate, now: Date()),
            afterTitle: LocalizedStringResource("formReview.compare.now").resolved(in: locale)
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

    /// Only when today's answer also has questions the one before did not.
    @ViewBuilder
    private func wholeTotal(_ indicator: FormReviewContent.ComparedIndicator) -> some View {
        if let total = indicator.wholeTotal {
            let version = comparison.version
            Text(LocalizedStringResource(
                "formReview.compare.wholeTotal",
                defaultValue: "With the new questions in version \(version), today's total is \(total)."
            ))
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
                    ForEach(rows) { answerRow($0) }
                }
            }
        }
    }

    private func answerRow(_ row: FormReviewContent.ComparedRow) -> some View {
        let none = LocalizedStringResource("formReview.noAnswer").resolved(in: locale)
        let before = row.before ?? none
        let after = row.after ?? none
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: row.question).font(Typography.meta).foregroundStyle(Palette.ink2)
            Group {
                if row.isSame {
                    Text(LocalizedStringResource("formReview.compare.same", defaultValue: "Same: \(after)"))
                } else {
                    Text(LocalizedStringResource(
                        "formReview.compare.changed",
                        defaultValue: "\(BidiIsolate.wrap(before)) → \(BidiIsolate.wrap(after))"
                    ))
                    // With the screen, not with the first letter: in Arabic, answers in Latin letters put the new one
                    // where the old one is read.
                    .writingDirection(strategy: .layoutBased)
                    .fontWeight(.semibold)
                }
            }
            .font(Typography.callout)
            .foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringResource(
            "formReview.compare.spoken", defaultValue: "\(row.question). Before: \(before). Now: \(after)."
        )))
        .accessibilityIdentifier("formReview.compare.answer.\(row.id.uuidString)")
    }

    private func versionText(_ version: Int) -> String {
        LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
    }
}
