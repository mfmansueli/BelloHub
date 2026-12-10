//
//  FormGallerySheet.swift
//  BelloHub
//

import SwiftUI

/// The creating gallery (A20a, D221): "New form" and "New consent" open it directly, with Blank first and then the
/// templates of that kind, filtered by profession and starting on hers (the app's `FilterMenu`, D222). A template
/// opens its whole preview before she uses it (`FormTemplatePreviewPage`). Looking is free on every plan; making one
/// needs Pro (D121), which the host checks. From the send sheet it offers only the templates (Blank has its own button
/// there) and stays up, so the builder takes its place.
struct FormGallerySheet: View {
    let kind: CustomFormKind
    let templates: [FormTemplate]
    let needsPro: Bool
    var offersBlank = true
    /// The send sheet keeps its own sheet up: the builder opens in the gallery's place.
    var dismissesOnChoice = true
    let onBlank: () -> Void
    let onUse: (FormTemplate) -> Void

    @State private var filter: ProfessionID?
    @State private var names: [ProfessionID: String] = [:]
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private let offered: [ProfessionID]

    /// `professions` are hers: the filter starts on the first one that has templates.
    init(
        kind: CustomFormKind, templates: [FormTemplate], professions: [ProfessionID], needsPro: Bool,
        offersBlank: Bool = true, dismissesOnChoice: Bool = true,
        onBlank: @escaping () -> Void = {}, onUse: @escaping (FormTemplate) -> Void
    ) {
        self.kind = kind
        self.templates = templates
        self.needsPro = needsPro
        self.offersBlank = offersBlank
        self.dismissesOnChoice = dismissesOnChoice
        self.onBlank = onBlank
        self.onUse = onUse
        let offered = FormGalleryRules.professions(in: templates, hers: professions)
        self.offered = offered
        _filter = State(initialValue: FormGalleryRules.initialFilter(hers: professions, offered: offered))
    }

    private var shown: [FormTemplate] {
        FormGalleryRules.matching(FormGalleryRules.filtered(templates, by: filter), query: query, locale: locale)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    if offersBlank { blank }
                    if !templates.isEmpty { templateList }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .accessibilityIdentifier("formTemplate.list")
            // The native search in the bar (A20a, #29), as on Forms (F1s): she finds a template by its name.
            .belloSearch(text: $query)
            .onClientMist(nil)
            .navigationTitle(Text(kind == .consent ? "forms.create.consent" : "forms.create.form"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { closeItem }
            .navigationDestination(for: FormTemplate.self) { template in
                FormTemplatePreviewPage(template: template, needsPro: needsPro) { choose { onUse(template) } }
            }
        }
        .task(id: locale.identifier) { names = professionNames() }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Sections

    private var blank: some View {
        ListCard {
            Button { choose(onBlank) } label: {
                SettingsRow(
                    icon: .plus, area: .forms, title: Text("formsNew.blank"),
                    subtitle: Text(kind == .consent ? "consentEditor.new.hint" : "formsNew.blank.hint"),
                    badge: needsPro ? Text("forms.pro.badge") : nil, showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("formTemplate.blank")
        }
        .environment(\.isOnMist, false)
    }

    private var templateList: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("formTemplate.list.title"),
                trailing: FormGalleryRules.showsFilter(professions: offered) ? .control(AnyView(filterMenu)) : .none,
                placement: .inline
            )
            if shown.isEmpty { noMatch }
            ListCard {
                ForEach(shown) { template in
                    NavigationLink(value: template) { row(template) }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("formTemplate.row.\(template.key)")
                }
            }
            .environment(\.isOnMist, false)
            Text("forms.templates.footer")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func row(_ template: FormTemplate) -> some View {
        // The name gets smaller before a word of it breaks (#10); one summary line keeps the rows compact (#29).
        ListRowContent(
            title: Text(verbatim: template.form.title), titleWords: template.form.title, accessories: [.chevron]
        ) {
            IconTile(icon: template.form.kind == .consent ? .signature : .document, area: .forms)
        } details: {
            Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var noMatch: some View {
        Text("clients.noMatches.search")
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .accessibilityIdentifier("formTemplate.noMatch")
    }

    /// The profession filter (A20c-filtro): "All professions" first, then hers, then the others with a template.
    private var filterMenu: some View {
        FilterMenu(
            selection: $filter, all: nil, options: offered.map(Optional.some),
            label: { profession in
                profession.map { Text(verbatim: names[$0] ?? $0.rawValue) } ?? Text("formTemplate.filter.all")
            },
            identifier: "formTemplate.filter",
            optionIdentifier: { "formTemplate.filter.\($0?.rawValue ?? "all")" }
        )
    }

    @ToolbarContentBuilder
    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("formTemplate.close")
                .keyboardShortcut(.cancelAction)
        }
    }

    // MARK: - Private

    private func choose(_ action: () -> Void) {
        action()
        if dismissesOnChoice { dismiss() }
    }

    /// The professions' names in the interface language; a missing catalog leaves the raw keys, never a blank.
    private func professionNames() -> [ProfessionID: String] {
        guard let catalog = try? ProfessionCatalog.loadBundled(localization: AppLocalization(locale: locale)) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: offered.compactMap { profession in
            catalog.entry(for: profession).map { (profession, $0.name) }
        })
    }
}

#if DEBUG
#Preview {
    FormGallerySheet(kind: .questions, templates: [], professions: [.esthetician], needsPro: false) { _ in }
}
#endif
