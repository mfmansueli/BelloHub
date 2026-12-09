//
//  HealthFormDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of A19-detalhe: the name and "Free · version N", Send as on every form's detail (F6, D219), its usage, and
/// "Questions you ask" (A19a) one step in. "Fill in here" comes with the in-person mode (P4).
struct HealthFormDetailContentView: View {
    @State private var viewModel: HealthFormDetailViewModel
    @Environment(\.locale) private var locale

    init(viewModel: @autoclosure () -> HealthFormDetailViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                header
                FormDetailSendButton(
                    title: "forms.page.sendShort", hint: "forms.page.send", identifier: "healthFormDetail.send",
                    action: viewModel.send
                )
                if let usage = viewModel.usage { FormUsageSection(usage: usage) }
                ListCard { questionsRow }
                    .environment(\.isOnMist, false)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("healthFormDetail.scroll")
        .onClientMist(nil)
        .navigationTitle(Text("forms.page.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .formsHost(viewModel.host)
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            WordFitTitle(text: LocalizedStringResource("forms.health.title").resolved(in: locale))
            Text(verbatim: FormsWording.healthSummary(version: viewModel.version, locale: locale))
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("healthFormDetail.header")
    }

    private var questionsRow: some View {
        Button { viewModel.openQuestions() } label: {
            SettingsRow(
                icon: .list, area: .forms, title: Text("formTemplates.askTitle"),
                subtitle: Text("formTemplates.askHelp"), showsChevron: true
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("healthFormDetail.questions")
    }
}
