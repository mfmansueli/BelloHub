//
//  FormsLibraryContentView.swift
//  BelloHub
//

import SwiftUI

/// Mais › Formulários: her forms first (with what waits for her and what she left half-done), the health form, and
/// what she archived. New ones start from the + (blank or a template); with none yet the templates are in sight.
struct FormsLibraryContentView: View {
    @State private var viewModel: FormsLibraryViewModel
    @Environment(\.locale) private var locale

    init(viewModel: @autoclosure () -> FormsLibraryViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                if !viewModel.planEnded { ScreenIntro("forms.intro") }
                notices
                if viewModel.isLoading {
                    Skeleton(height: 160, cornerRadius: Radius.card)
                } else if viewModel.isEmpty {
                    emptyState
                } else if viewModel.hasLoaded {
                    FormsLibraryList(viewModel: viewModel)
                }
                healthForm
                if viewModel.archivedCount > 0 { archived }
                if viewModel.isEmpty, !viewModel.isLoading {
                    StatusLine(text: Text("forms.footer.send"), icon: .info)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("forms.scroll")
        .background(Palette.bg)
        .navigationTitle(Text("more.row.forms"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .belloSearch(text: $viewModel.query, isOn: viewModel.showsSearch)
        .formsHost(viewModel.host)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            if viewModel.access.canCreate {
                Menu {
                    Button { viewModel.host.create() } label: {
                        Label { Text("formsNew.blank") } icon: { Image(icon: .plus) }
                    }
                    .accessibilityIdentifier("formsNew.blank")
                    if !viewModel.templates.isEmpty {
                        FormTemplateMenuItems(templates: viewModel.templates) { viewModel.host.create($0) }
                    }
                } label: {
                    Image(icon: .plus)
                }
                .accessibilityLabel(Text("forms.create"))
                .accessibilityIdentifier("forms.createButton")
            } else {
                Button { viewModel.host.create() } label: { Image(icon: .plus) }
                    .accessibilityLabel(Text("forms.create"))
                    .accessibilityHint(Text("forms.pro.badge"))
                    .accessibilityIdentifier("forms.createButton")
            }
        }
    }

    // MARK: - Notices

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
        }
        if viewModel.planEnded {
            FormNotice(
                style: .info, title: "forms.ended.title", message: "forms.ended.message", icon: .lock,
                actionTitle: "formsPro.seePlans", actionIdentifier: "forms.ended.seePlans"
            ) { viewModel.host.proReason = .create }
            .accessibilityIdentifier("forms.ended")
        }
        if viewModel.countsFailed {
            FormNotice(
                style: .warning, title: "forms.counts.failed.title", message: "forms.counts.failed.message",
                actionTitle: "formSend.tryAgain", actionIdentifier: "forms.counts.retry", action: viewModel.recount
            )
            .accessibilityIdentifier("forms.counts.failed")
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var emptyState: some View {
        Button { viewModel.host.create() } label: {
            HStack(spacing: Spacing.sm) {
                Text("forms.create")
                if !viewModel.access.canCreate { LabelBadge(text: Text("forms.pro.badge"), tint: .neutral) }
            }
        }
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier("forms.empty.create")
        let templates = viewModel.templates
        if !templates.isEmpty {
            SettingsSection(title: "forms.section.templates") {
                ListCard {
                    ForEach(templates) { template in
                        Button { viewModel.host.create(template) } label: {
                            FormTemplateRow(template: template, needsPro: !viewModel.access.canCreate)
                        }
                        .buttonStyle(.belloRow)
                        .accessibilityHint(Text("forms.template.use.hint"))
                        .accessibilityIdentifier("forms.template.\(template.key)")
                    }
                }
                Text("forms.templates.footer")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var healthForm: some View {
        SettingsSection(title: "forms.section.health") {
            ListCard {
                Button { viewModel.host.route = .health } label: {
                    SettingsRow(
                        icon: .shield, tint: .sage, title: Text("forms.health.title"),
                        subtitle: Text(verbatim: healthSubtitle), showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("forms.healthRow")
            }
        }
    }

    private var archived: some View {
        let count = viewModel.archivedCount
        return Button { viewModel.host.route = .archived } label: {
            Text(LocalizedStringResource("forms.archived.see", defaultValue: "See archived (\(count))"))
                .frame(minHeight: Spacing.touchTarget)
        }
        .buttonStyle(.belloLink)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("forms.archivedLink")
    }

    private var healthSubtitle: String {
        let free = LocalizedStringResource("formSend.choice.free").resolved(in: locale)
        guard let version = viewModel.healthVersion else { return free }
        return [
            free,
            LocalizedStringResource("forms.health.version", defaultValue: "version \(version)").resolved(in: locale)
        ].joined(separator: " · ")
    }
}
