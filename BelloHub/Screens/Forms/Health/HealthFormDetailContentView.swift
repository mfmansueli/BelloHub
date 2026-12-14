//
//  HealthFormDetailContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of A19-detalhe: the name and "Free · version N", Send and "Fill in here" as on every form's detail (F6,
/// D219), its usage, "Questions you ask" (A19a) one step in and "See it as the client does".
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
                FormDetailActions(
                    sendTitle: "forms.page.sendShort", sendHint: "forms.page.send", identifier: "healthFormDetail",
                    onSend: viewModel.send, onFillHere: viewModel.fillHere
                )
                if let usage = viewModel.usage { FormUsageSection(usage: usage) }
                ListCard {
                    questionsRow
                    if viewModel.canPreview { previewRow }
                }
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

    private var previewRow: some View {
        Button {
            viewModel.preview(
                title: LocalizedStringResource("formSend.choice.health").resolved(in: locale),
                noneLabel: LocalizedStringResource("health.answer.none").resolved(in: locale)
            )
        } label: {
            SettingsRow(icon: .play, area: .forms, title: Text("forms.detail.seeAsClient"), showsChevron: true)
        }
        .buttonStyle(.belloRow)
        .accessibilityHint(Text("forms.page.test.hint"))
        .accessibilityIdentifier("healthFormDetail.seeAsClient")
    }
}
