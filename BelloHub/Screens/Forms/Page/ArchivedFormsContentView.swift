//
//  ArchivedFormsContentView.swift
//  BelloHub
//

import SwiftUI

struct ArchivedFormsContentView: View {
    let forms: FormsService
    @State private var host: FormsHost
    let count: (CustomForm) -> Int?
    let restore: (CustomForm) async throws -> Void
    let deletion: FormDeletion
    @State private var deleting: RemovalRequest<CustomForm>?
    @State private var errorMessage: String?
    @Environment(\.locale) private var locale

    init(
        forms: FormsService, host: @autoclosure () -> FormsHost, count: @escaping (CustomForm) -> Int?,
        restore: @escaping (CustomForm) async throws -> Void, deletion: FormDeletion
    ) {
        self.forms = forms
        _host = State(initialValue: host())
        self.count = count
        self.restore = restore
        self.deletion = deletion
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                ScreenIntro("forms.archived.intro")
                if let errorMessage { ErrorNotice(message: errorMessage) }
                if forms.archived.isEmpty {
                    EmptyState(
                        icon: .archive, title: "forms.archived.empty.title", message: "forms.archived.empty.message"
                    )
                    .accessibilityIdentifier("forms.archived.empty")
                } else {
                    ListCard {
                        ForEach(forms.archived) { row($0) }
                    }
                    .environment(\.isOnMist, false)
                    .formDeleteDialog(
                        $deleting, anchor: .row { (request: RemovalRequest<CustomForm>) in request.item.id }
                    ) { form in
                        Task { errorMessage = await deletion.delete(form) }
                    }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .onClientMist(nil)
        .navigationTitle(Text("forms.archived.title"))
        .navigationBarTitleDisplayMode(.inline)
        .formsHost(host)
    }

    private func row(_ form: CustomForm) -> some View {
        RowWithEnd(title: form.title, leadingWidth: IconTile.side + Spacing.row) {
            Button { host.route = .page(formID: form.formID) } label: {
                ListRowContent(title: Text(verbatim: form.title)) {
                    IconTile(icon: .archive, area: .forms)
                } details: {
                    Text(verbatim: FormsWording.librarySummary(form, responses: count(form), locale: locale))
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.belloRow)
            .contextMenu { deleteItem(form) }
            .accessibilityActions { deleteItem(form) }
            .accessibilityIdentifier("forms.archived.\(form.formID.uuidString)")
        } end: {
            Button { Task { await restoreNow(form) } } label: {
                LabelBadge(text: Text("forms.action.restore"))
                    .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(LocalizedStringResource(
                "forms.archived.restoreNamed", defaultValue: "Restore \(form.title)"
            )))
            .accessibilityIdentifier("forms.archived.restore.\(form.formID.uuidString)")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .confirmationRow(form.id)
    }

    @ViewBuilder
    private func deleteItem(_ form: CustomForm) -> some View {
        if deletion.canDelete(form) {
            FormDeleteItem { deleting = .delete(form) }
        }
    }

    private func restoreNow(_ form: CustomForm) async {
        do {
            try await restore(form)
            errorMessage = nil
        } catch {
            errorMessage = LocalizedStringResource("forms.error.save").resolved(in: locale)
        }
    }
}
