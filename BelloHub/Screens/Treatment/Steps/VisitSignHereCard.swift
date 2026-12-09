//
//  VisitSignHereCard.swift
//  BelloHub
//

import SwiftUI

/// "Sign here" in the visit (F13, P4, D243): her consents this client has not signed yet, each a row that hands the
/// iPhone to the client in client mode. A suggestion only, it never stops the visit; signed, the row goes. Without Pro
/// a tap opens the plan (D242). P8 later puts the service's own consent first.
struct VisitSignHereCard: View {
    let viewModel: TreatmentFlowViewModel
    @State private var request: ClientModeRequest?
    @State private var showsPro = false
    @Environment(FormsService.self) private var forms: FormsService?

    private var unsigned: [CustomForm] {
        guard let forms else { return [] }
        return ClientModeEntryRules.unsigned(forms.forms, records: viewModel.consents)
    }

    var body: some View {
        card.task { if let forms, !forms.hasLoaded { try? await forms.load() } }
    }

    @ViewBuilder
    private var card: some View {
        if !unsigned.isEmpty, !viewModel.isLocked {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                SectionHeader(title: "visitForm.signHere.header")
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    ForEach(unsigned) { form in row(form) }
                }
            }
            .clientMode($request) { saved in
                if saved { Task { await viewModel.reloadConsents() } }
            }
            .belloSheet(isPresented: $showsPro) { FormsProSheet() }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("visitForm.signHere")
        }
    }

    private func row(_ form: CustomForm) -> some View {
        Button { open(form) } label: {
            ListRowContent(title: Text(verbatim: form.title), titleWords: form.title, accessories: [.chevron]) {
                IconTile(icon: .signature, area: .forms)
            } details: {
                Text("visitForm.signHere.detail")
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("visitForm.signHere.hint"))
        .accessibilityIdentifier("visitForm.signHere.\(form.formID.uuidString)")
    }

    private func open(_ form: CustomForm) {
        guard let forms, let client = viewModel.client else { return }
        guard forms.currentAccess.canSend else {
            showsPro = true
            return
        }
        request = ClientModeRequest(clientID: client.id, clientName: client.name, form: form)
    }
}
