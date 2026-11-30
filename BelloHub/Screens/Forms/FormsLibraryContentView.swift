//
//  FormsLibraryContentView.swift
//  BelloHub
//

import SwiftUI

/// The library of Mais › Forms, as in the prototype: "Create form" (Pro), her forms, the templates of her professions
/// with "Use", the health form (free), and where sending happens. Without Pro, Create and Use carry the Pro badge and
/// open the Pro sheet; her forms still open, read-only (D121).
struct FormsLibraryContentView: View {
    @State private var viewModel: FormsLibraryViewModel
    @Environment(\.locale) private var locale

    init(viewModel: FormsLibraryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                header
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message, actionTitle: "health.retry", action: viewModel.reload)
                }
                yourForms
                templates
                healthForm
                StatusLine(text: Text("forms.footer.send"), icon: .info)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .background(Palette.bg)
        .navigationTitle(Text("more.row.forms"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("forms.screen")
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .navigationDestination(item: $viewModel.builder) { route in
            FormBuilderView(draft: route.draft)
        }
        .navigationDestination(isPresented: $viewModel.showsHealth) { FormTemplatesView() }
        .belloSheet(isPresented: $viewModel.showsNewForm, onDismiss: viewModel.newFormSheetDismissed) {
            NewFormSheet(templates: viewModel.templates, onPick: viewModel.pick)
        }
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet() }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            ScreenIntro("forms.intro")
            Button(action: viewModel.create) {
                HStack(spacing: Spacing.sm) {
                    Image(icon: .plus).accessibilityHidden(true)
                    Text("forms.create")
                    if !viewModel.access.canCreate {
                        LabelBadge(text: Text("forms.pro.badge"), tint: .neutral)
                    }
                }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("forms.createButton")
            Text("forms.create.hint")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var yourForms: some View {
        SettingsSection(title: "forms.section.yours") {
            if viewModel.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget)
            } else if viewModel.yours.isEmpty {
                VStack(spacing: Spacing.xs) {
                    Text("forms.empty.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text("forms.empty.body").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(Spacing.lg)
                .belloCard()
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("forms.empty")
            } else {
                ListCard {
                    ForEach(viewModel.yours) { form in
                        Button { viewModel.open(form) } label: {
                            FormLibraryRow(form: form, responses: viewModel.responses(for: form))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("forms.form.\(form.formID.uuidString)")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var templates: some View {
        let templates = viewModel.templates
        if !templates.isEmpty {
            SettingsSection(title: "forms.section.templates") {
                ListCard {
                    ForEach(templates) { template in
                        Button { viewModel.use(template) } label: {
                            FormTemplateRow(template: template, needsPro: !viewModel.access.canCreate)
                        }
                        .buttonStyle(.plain)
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
                Button { viewModel.showsHealth = true } label: {
                    SettingsRow(
                        icon: .shield, tint: .sage, title: Text("forms.health.title"),
                        subtitle: healthSubtitle, showsChevron: true
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("forms.healthRow")
            }
        }
    }

    private var healthSubtitle: Text? {
        guard let version = viewModel.healthVersion else { return nil }
        return Text(LocalizedStringResource("forms.health.version", defaultValue: "version \(version)"))
    }
}
