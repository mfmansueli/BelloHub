//
//  FormLinksContentView.swift
//  BelloHub
//

import SwiftUI

struct FormLinksContentView: View {
    @State private var viewModel: FormLinksViewModel
    @State private var host: FormsHost
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    private let title: String

    init(viewModel: @autoclosure () -> FormLinksViewModel, host: @autoclosure () -> FormsHost, title: String) {
        _viewModel = State(initialValue: viewModel())
        _host = State(initialValue: host())
        self.title = title
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.hasLoaded {
                    if viewModel.waiting.isEmpty, viewModel.ended.isEmpty { empty }
                    section(waitingTitle, links: viewModel.waiting)
                    section(Text("formLinks.ended"), links: viewModel.ended)
                } else if viewModel.failed {
                    ErrorNotice(
                        message: LocalizedStringResource("formSend.error.load").resolved(in: locale),
                        actionTitle: "health.retry", action: viewModel.reload
                    )
                    .accessibilityIdentifier("formLinks.error")
                } else {
                    Skeleton(height: 160, cornerRadius: Radius.card)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formLinks.scroll")
        .background(Palette.bg)
        .navigationTitle(Text("forms.page.links"))
        .navigationSubtitle(Text(verbatim: title))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .formsHost(host)
    }

    private var empty: some View {
        EmptyState(icon: .link, title: "formLinks.empty.title", message: "formLinks.empty.message")
            .accessibilityIdentifier("formLinks.empty")
    }

    private var waitingTitle: Text {
        let count = viewModel.waiting.count
        return Text(LocalizedStringResource("formLinks.waiting", defaultValue: "Waiting for an answer (\(count))"))
    }

    @ViewBuilder
    private func section(_ title: Text, links: [FormLink]) -> some View {
        if !links.isEmpty {
            SectionHeader(title: title)
            ListCard {
                ForEach(links) { link in
                    Button { host.open(link, formID: viewModel.formID) } label: { row(link) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("formLinks.row.\(link.id.uuidString)")
                }
            }
        }
    }

    private func row(_ link: FormLink) -> some View {
        let state = viewModel.state(of: link)
        let name = viewModel.names[link.clientID]
            ?? LocalizedStringResource("calendar.visit.unknownClient").resolved(in: locale)
        return ListRowContent(title: Text(verbatim: name), accessories: [.chevron]) {
            PhotoAvatar(name: name, ownerID: link.clientID, size: 44).fixedAvatarText()
        } details: {
            Text(verbatim: when(link, state: state))
        } badges: {
            StatusChip(text: Text(verbatim: state.label), style: style(state))
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Words

    /// Until when an open link works; for the others, when it ended.
    private func when(_ link: FormLink, state: FormLinkState) -> String {
        switch state {
        case .created, .copied, .shared:
            let day = formatters.recentDate(link.expiresAt, now: Date())
            return LocalizedStringResource("formLinks.until", defaultValue: "Works until \(day)").resolved(in: locale)
        case .answered: return moment(link.answeredAt ?? link.createdAt)
        case .expired: return formatters.recentDate(link.expiresAt, now: Date())
        case .ending: return moment(link.cancelRequestedAt ?? link.createdAt)
        case .ended: return moment(link.cancelledAt ?? link.createdAt)
        }
    }

    private func moment(_ date: Date) -> String {
        formatters.recentMoment(date, now: Date())
    }

    private func style(_ state: FormLinkState) -> StatusStyle {
        switch state {
        case .answered: StatusPalette.confirmed
        case .shared: StatusPalette.pending
        case .created, .copied, .ending: StatusPalette.info
        case .expired, .ended: StatusPalette.completed
        }
    }

    private var formatters: Formatters {
        .forms(profile: profile, locale: locale)
    }
}
