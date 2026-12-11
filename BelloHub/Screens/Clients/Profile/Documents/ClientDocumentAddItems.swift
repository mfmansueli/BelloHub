//
//  ClientDocumentAddItems.swift
//  BelloHub
//

import SwiftUI

/// The items of Documents' Add menu (F7 as a native menu, CV-DO2, D272): "From paper" on top, with the Apple
/// Intelligence symbol where this iPhone has it, opening the same sources as Forms' paper door (F1-ia); then what
/// the client does on her phone (by link), then what is done now on this iPhone. Fill in and Sign open client mode
/// directly. Items whose action is nil are left out.
struct ClientDocumentAddItems: View {
    let showsIntelligence: Bool
    let canScan: Bool
    let onPaper: (FormImportStart) -> Void
    let actions: ClientDocumentActions
    let onSignedPaper: () -> Void
    let onFile: () -> Void
    let onPatchTest: () -> Void

    var body: some View {
        Menu {
            FormImportSourceMenuItems(canScan: canScan, onPick: onPaper)
        } label: {
            Label {
                Text("clientRecord.documents.add.fromPaper")
            } icon: {
                Image(icon: showsIntelligence ? .appleIntelligence : .scan)
            }
        }
        .accessibilityIdentifier("clientRecord.documents.fromPaper")
        Section {
            item("clientRecord.documents.sendForm", icon: .send, id: "sendForm", perform: actions.sendForm)
            if let askSignature = actions.askSignature {
                item(
                    "clientRecord.documents.askSignature", icon: ClientDocumentKind.consent.icon, id: "askSignature",
                    perform: askSignature
                )
            }
        } header: {
            Text("clientRecord.documents.add.part.phone")
        }
        Section {
            if let fillHere = actions.fillHere {
                item("clientRecord.documents.fillForm", icon: ClientDocumentKind.form.icon, id: "fillForm") {
                    fillHere(.questions)
                }
                item("clientRecord.documents.signConsent", icon: ClientDocumentKind.consent.icon, id: "signConsent") {
                    fillHere(.consent)
                }
            }
            item(
                "clientRecord.documents.signedPaper", icon: ClientDocumentKind.consent.icon, id: "addConsent",
                perform: onSignedPaper
            )
            item("clientRecord.documents.file", icon: ClientDocumentKind.file.icon, id: "addFile", perform: onFile)
            item(
                "clientRecord.documents.patchTest", icon: ClientDocumentKind.patchTest.icon, id: "recordPatchTest",
                perform: onPatchTest
            )
        } header: {
            Text("clientRecord.documents.add.part.here")
        }
    }

    private func item(
        _ title: LocalizedStringKey, icon: Icon, id: String, perform: @escaping () -> Void
    ) -> some View {
        Button(action: perform) {
            Label { Text(title) } icon: { Image(icon: icon) }
        }
        .accessibilityIdentifier("clientRecord.documents.\(id)")
    }
}
