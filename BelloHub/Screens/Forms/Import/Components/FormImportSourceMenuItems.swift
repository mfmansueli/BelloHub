//
//  FormImportSourceMenuItems.swift
//  BelloHub
//

import SwiftUI

/// The items of the paper door's native menu (forms plan decision 7, F1-ia, D225): Scan, Photos, Files. Scan is left
/// out where the iPhone has no document camera (the simulator), so no item leads to an error.
struct FormImportSourceMenuItems: View {
    var canScan = true
    let onPick: (FormImportStart) -> Void

    var body: some View {
        if canScan {
            Button { onPick(.scan) } label: {
                Label { Text("ai.menu.scan") } icon: { Image(icon: .scan) }
            }
            .accessibilityIdentifier("formImport.menu.scan")
        }
        Button { onPick(.photos) } label: {
            Label { Text("ai.menu.photos") } icon: { Image(icon: .image) }
        }
        .accessibilityIdentifier("formImport.menu.photos")
        Button { onPick(.files) } label: {
            Label { Text("ai.menu.files") } icon: { Image(icon: .document) }
        }
        .accessibilityIdentifier("formImport.menu.files")
    }
}
