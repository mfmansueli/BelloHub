//
//  FormAnswersList.swift
//  BelloHub
//

import SwiftUI

/// The answers of a form, newest first. Its page shows the first to see, with "All (6)" beside the title; the list of
/// answers shows them all, with To see / All as chips. The rows say when, the version when the form has changed since,
/// and with points how many; the chip says whether she has seen it.
struct FormAnswersList: View {
    @Bindable var viewModel: FormAnswersViewModel
    /// The page shows the first few; the list of answers shows them all, with points.
    var limit: Int?
    var showsPoints = false
    let open: (FormsRoute) -> Void

    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if limit == nil { filters } else { header }
            content
        }
    }

    // MARK: - Title and filter

    private var header: some View {
        SectionHeader(title: Text(verbatim: label(viewModel.filter)), trailing: seeAll, placement: .inline)
    }

    /// Nothing to open before the first answer.
    private var seeAll: SectionHeader.Trailing {
        guard let count = viewModel.count(.all), count > 0 else { return .none }
        return .action(Text(verbatim: label(.all)), identifier: "formAnswers.seeAll") {
            open(.responses(formID: viewModel.formID))
        }
    }

    private var filters: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
            ForEach(FormAnswersViewModel.Filter.allCases) { filter in
                Button { viewModel.filter = filter } label: { Text(verbatim: label(filter)) }
                    .buttonStyle(.belloChip(selected: viewModel.filter == filter))
                    .accessibilityAddTraits(viewModel.filter == filter ? .isSelected : [])
                    .accessibilityIdentifier("formAnswers.filter.\(filter.rawValue)")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("formAnswers.filter"))
        .accessibilityIdentifier("formAnswers.filter")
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
        ListCard(dividerInset: Spacing.md) {
            ForEach(limit.map { Array(viewModel.shown.prefix($0)) } ?? viewModel.shown) { row in
                Button { open(.review(clientID: row.clientID, responseID: row.id)) } label: { answer(row) }
                    .buttonStyle(.belloRow)
                    .accessibilityIdentifier("formAnswers.row.\(row.id.uuidString)")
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
        .padding(.vertical, Spacing.row)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Words

    private func details(_ row: FormAnswerRow) -> String {
        var parts = [formatters.recentMoment(row.date, now: Date())]
        if let current = viewModel.currentVersion, row.version != current {
            let version = row.version
            parts.append(
                LocalizedStringResource("forms.health.version", defaultValue: "version \(version)").resolved(in: locale)
            )
        }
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
        // A zero is said by the empty list under it.
        let count = viewModel.count(filter).flatMap { $0 > 0 ? $0 : nil }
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
        .forms(profile: profile, locale: locale)
    }
}
