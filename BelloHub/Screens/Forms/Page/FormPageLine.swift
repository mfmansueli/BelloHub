//
//  FormPageLine.swift
//  BelloHub
//

import SwiftUI

/// The answers and links of one form on one line by month (D163, F3), with Filter at the first header: all, to see, or
/// links. What could not be read says so, with Try again, and never as none.
struct FormPageLine: View {
    let answers: FormAnswersViewModel
    let links: FormLinksViewModel
    let openAnswer: (FormAnswerRow) -> Void
    let openLink: (FormLink) -> Void

    @State private var filter = FormPageFilter.all
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if answers.loadFailed { answersFailed }
            if links.failed { linksFailed }
            if answers.hasLoaded || links.hasLoaded {
                line
            } else if !answers.loadFailed {
                Skeleton(height: 160, cornerRadius: Radius.card)
                    .accessibilityIdentifier("formAnswers.loading")
            }
        }
        // Contain, then name: the rows keep their own identifiers.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formPage.line")
    }

    @ViewBuilder
    private var line: some View {
        let months = months
        if months.isEmpty {
            header(Text("formAnswers.title"), isFirst: true)
            // What could not be read is never "none": its notice is already on the page.
            if filter == .links ? links.hasLoaded : answers.hasLoaded { empty }
        } else {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(months) { month in
                    header(
                        Text(verbatim: formatters.monthHeader(month.start, now: Date())),
                        isFirst: month.id == months.first?.id
                    )
                    ForEach(month.items) { item in
                        FormPageRow(
                            item: item, currentVersion: answers.currentVersion, formatters: formatters, now: Date(),
                            isLast: item.id == month.items.last?.id
                        ) { open(item) }
                    }
                }
            }
        }
    }

    private func header(_ title: Text, isFirst: Bool) -> some View {
        SectionHeader(
            title: title, trailing: isFirst && hasAnything ? .control(AnyView(filterMenu)) : .none, placement: .inline
        )
        .padding(.top, isFirst ? 0 : Spacing.sm)
        .padding(.bottom, Spacing.row)
    }

    private var filterMenu: some View {
        FilterMenu(
            selection: $filter, all: .all, options: [.toSee, .links], label: { Text(verbatim: label($0)) },
            identifier: "formAnswers.filter", optionIdentifier: { "formAnswers.filter.\($0.rawValue)" }
        )
    }

    /// "To see (2)"; a zero is said by the empty line under it.
    private func label(_ choice: FormPageFilter) -> String {
        guard choice == .toSee, let count = answers.count(.toSee), count > 0 else {
            return choice.title.resolved(in: locale)
        }
        return LocalizedStringResource("formAnswers.toSee.count", defaultValue: "To see (\(count))")
            .resolved(in: locale)
    }

    @ViewBuilder
    private var empty: some View {
        switch filter {
        case .all:
            EmptyState(icon: .document, title: "formAnswers.empty.title", message: "formAnswers.empty.message")
                .accessibilityIdentifier("formAnswers.empty")
        case .toSee:
            Text("formAnswers.empty.toSee")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("formAnswers.empty")
        case .links:
            EmptyState(icon: .link, title: "formLinks.empty.title", message: "formLinks.empty.message")
                .accessibilityIdentifier("formLinks.empty")
        }
    }

    // MARK: - Failures

    private var answersFailed: some View {
        FormNotice(
            style: .warning, title: "formAnswers.failed.title", message: "forms.counts.failed.message",
            actionTitle: "formSend.tryAgain", actionIdentifier: "formAnswers.retry", action: answers.reload
        )
        .accessibilityIdentifier("formAnswers.error")
    }

    private var linksFailed: some View {
        ErrorNotice(
            message: LocalizedStringResource("formSend.error.load").resolved(in: locale),
            actionTitle: "health.retry", action: links.reload
        )
        .accessibilityIdentifier("formLinks.error")
    }

    // MARK: - Helpers

    private var hasAnything: Bool { !answers.rows.isEmpty || !links.shown.isEmpty }

    private var months: [FormPageItem.Month] {
        FormPageItem.months(
            answers: answers.rows, links: links.shown, filter: filter, calendar: formatters.calendar
        )
    }

    private func open(_ item: FormPageItem) {
        switch item.kind {
        case .answer(let row): openAnswer(row)
        case .link(let entry): openLink(entry.link)
        }
    }

    private var formatters: Formatters { .forms(profile: profile, locale: locale) }
}
