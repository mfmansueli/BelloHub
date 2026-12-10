//
//  FormSendTargetCard.swift
//  BelloHub
//

import SwiftUI

/// Who the form is for and which form it is, each with Change (D163, F4). From the record the client is known, so
/// her row is not there (F8a, D220). The form's row is there only while one form is shown; the list of forms takes
/// its place.
struct FormSendTargetCard: View {
    let viewModel: FormSendViewModel

    @Environment(\.locale) private var locale

    private var showsClient: Bool { viewModel.context == .forms && viewModel.client != nil }
    private var showsForm: Bool { viewModel.showsOnlySelected && viewModel.selected != nil }

    @ViewBuilder
    var body: some View {
        if showsClient || showsForm { card }
    }

    private var card: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            if viewModel.context == .forms, let client = viewModel.client {
                FormSendTargetRow(
                    label: "formSend.to", value: client.name, identifier: "formSend.client",
                    hint: "formSend.client.change", action: viewModel.changeClient
                ) {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: IconTile.side)
                }
            }
            if viewModel.showsOnlySelected, let choice = viewModel.selected {
                FormSendTargetRow(
                    label: "formSend.form",
                    value: choice.title ?? LocalizedStringResource("formSend.choice.health").resolved(in: locale),
                    details: FormLinkWords.details(of: choice, locale: locale), needsPro: choice.needsPro,
                    identifier: "formSend.chosenForm", hint: "formSend.form.change", action: viewModel.showAllForms
                ) {
                    IconTile(icon: .document, area: .forms)
                }
            }
        }
        .environment(\.isOnMist, false)
        .disabled(viewModel.isWorking)
    }
}
