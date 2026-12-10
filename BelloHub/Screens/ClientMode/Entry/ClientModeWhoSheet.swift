//
//  ClientModeWhoSheet.swift
//  BelloHub
//

import SwiftUI

/// "Fill in here" from a form's or consent's detail (F6, D240): "Who is it for?", then client mode opens at once on
/// that form for the client she picked. The sheet goes once she hands back.
struct ClientModeWhoSheet: View {
    let form: CustomForm
    @State private var request: ClientModeRequest?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ClientPickerList { client in
                request = ClientModeRequest(clientID: client.id, clientName: client.name, form: form)
            }
            .safeAreaInset(edge: .bottom) {
                StatusLine(text: Text("clientMode.who.note"), icon: .info)
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.bg)
                    .accessibilityIdentifier("clientMode.who.note")
            }
            .navigationTitle(Text("formSend.who.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("clientMode.who.close")
                }
            }
        }
        .clientMode($request) { _ in dismiss() }
    }
}
