//
//  FormAnswersList.swift
//  BelloHub
//

import SwiftUI

/// The answers of a form, newest first: to see, or all. The rows say when, and with points how many; the chip says
/// whether she has seen it.
struct FormAnswersList: View {
    @Bindable var viewModel: FormAnswersViewModel
    /// The page shows the first few; the list of answers shows them all, with points.
    var limit: Int?
    var showsPoints = false
    let open: (FormsRoute) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SegmentedChoiceRow(
                title: "formAnswers.filter", selection: $viewModel.filter,
                options: FormAnswersViewModel.Filter.allCases, label: label, identifier: "formAnswers.filter",
                titleStyle: .menuOnly
            )
            content
        }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.loadFailed {
            FormNotice(
                style: .warning, title: "formAnswers.failed.title", message: "forms.counts.failed.message",
                actionTitle: "formSend.tryAgain", actionIdentifier: "formAnswers.retry", action: viewModel.reload
            )
            .accessibilityIdentifier("formAnswers.error")
        } else if !viewModel.hasLoaded {
            Skeleton(height: 72, cornerRadius: Radius.card)
                .accessibilityIdentifier("formAnswers.loading")
        } else if viewModel.shown.isEmpty {
            Text(viewModel.filter == .toSee ? "formAnswers.empty.toSee" : "formAnswers.empty.all")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.md)
                .belloCard()
                .accessibilityIdentifier("formAnswers.empty")
        } else {
            list
        }
    }

    private var list: some View {
        ListCard {
            ForEach(limit.map { Array(viewModel.shown.prefix($0)) } ?? viewModel.shown) { row in
                Button { open(.review(clientID: row.clientID, responseID: row.id)) } label: { answer(row) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("formAnswers.row.\(row.id.uuidString)")
            }
            if let limit, viewModel.shown.count > limit {
                Button { open(.responses(formID: viewModel.formID)) } label: {
                    let count = viewModel.shown.count
                    ListRowContent(
                        title: Text(LocalizedStringResource("formAnswers.seeAll", defaultValue: "See all \(count)")),
                        titleColor: Palette.roseText, accessories: [.chevron]
                    ) {
                        EmptyView()
                    } details: {
                        EmptyView()
                    }
                    .padding(.horizontal, Spacing.md)
                    .frame(minHeight: Spacing.gloveTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("formAnswers.seeAll")
            }
        }
    }

    private func answer(_ row: FormAnswerRow) -> some View {
        let name = row.clientName ?? LocalizedStringResource("calendar.visit.unknownClient").resolved(in: locale)
        return ListRowContent(title: Text(verbatim: name), accessories: [.chevron]) {
            PhotoAvatar(name: name, ownerID: row.clientID, size: 44).fixedAvatarText()
        } details: {
            Text(verbatim: details(row))
        } badges: {
            if row.isNew {
                StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.pending)
            } else {
                StatusChip(label: "clientRecord.timeline.reviewed", style: StatusPalette.completed)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Words

    private func details(_ row: FormAnswerRow) -> String {
        let day = formatters.recentDate(row.date, now: Date())
        var parts = ["\(day), \(formatters.time(row.date))"]
        if showsPoints {
            parts += row.points.map { score in
                let points = score.points
                let most = score.maxPoints
                return LocalizedStringResource(
                    "formAnswers.points", defaultValue: "\(points) of \(most) points"
                ).resolved(in: locale)
            }
        }
        return parts.joined(separator: " · ")
    }

    private func label(_ filter: FormAnswersViewModel.Filter) -> String {
        let count = viewModel.count(filter)
        switch (filter, count) {
        case (.toSee, let count?):
            return LocalizedStringResource("formAnswers.toSee.count", defaultValue: "To see (\(count))")
                .resolved(in: locale)
        case (.toSee, nil):
            return LocalizedStringResource("formAnswers.toSee").resolved(in: locale)
        case (.all, let count?):
            return LocalizedStringResource("formAnswers.all.count", defaultValue: "All (\(count))").resolved(in: locale)
        case (.all, nil):
            return LocalizedStringResource("formAnswers.all").resolved(in: locale)
        }
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: "USD")
    }
}
