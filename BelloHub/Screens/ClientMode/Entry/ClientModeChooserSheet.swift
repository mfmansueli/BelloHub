//
//  ClientModeChooserSheet.swift
//  BelloHub
//

import SwiftUI

/// "Fill in a form" or "Sign a consent" from a client's Documents › Add, under "On your iPhone" (F7, D240): her
/// forms or consents to pick one, and client mode opens on it at once, for that client. Without Pro a pick opens the
/// plan (filling in here follows Send's rule, D242). The sheet goes once she hands back.
struct ClientModeChooserSheet: View {
    let clientID: UUID
    let clientName: String
    let kind: CustomFormKind
    @State private var request: ClientModeRequest?
    @State private var showsPro = false
    @Environment(FormsService.self) private var forms
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var offered: [CustomForm] { ClientModeEntryRules.offered(forms.forms, kind: kind) }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text(kind == .consent ? "clientMode.choose.consent" : "clientMode.choose.form"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("clientMode.choose.close")
                    }
                }
        }
        .task { if !forms.hasLoaded { try? await forms.load() } }
        .clientMode($request) { _ in dismiss() }
        .belloSheet(isPresented: $showsPro) { FormsProSheet() }
    }

    @ViewBuilder
    private var content: some View {
        if offered.isEmpty {
            EmptyState(
                icon: kind == .consent ? .signature : .document,
                title: kind == .consent ? "clientMode.choose.noConsent.title" : "clientMode.choose.noForm.title",
                message: "clientMode.choose.none.message"
            )
            .accessibilityIdentifier("clientMode.choose.empty")
            .centeredOnScreen(showsMist: false)
        } else {
            ScrollView {
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    ForEach(offered) { form in row(form) }
                }
                .environment(\.isOnMist, false)
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .accessibilityIdentifier("clientMode.choose.list")
        }
    }

    private func row(_ form: CustomForm) -> some View {
        Button { pick(form) } label: {
            ListRowContent(title: Text(verbatim: form.title), titleWords: form.title, accessories: [.chevron]) {
                IconTile(icon: form.kind == .consent ? .signature : .document, area: .forms)
            } details: {
                Text(verbatim: FormsWording.pageSummary(form, locale: locale))
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientMode.choose.hint"))
        .accessibilityIdentifier("clientMode.choose.\(form.formID.uuidString)")
    }

    private func pick(_ form: CustomForm) {
        guard forms.currentAccess.canSend else {
            showsPro = true
            return
        }
        request = ClientModeRequest(clientID: clientID, clientName: clientName, form: form)
    }
}
