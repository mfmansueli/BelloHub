//
//  FormImportDebugRoute.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// `-uiRoute formImport`: the import sheet over an empty screen, so a UI test can drive it before the Forms screen's
/// door is wired in. A "Saved" line shows what it saved. DEBUG only; it never ships.
struct FormImportDebugRoute: View {
    @State private var isPresented = true
    @State private var saved: FormImportSaved?

    var body: some View {
        VStack(spacing: Spacing.md) {
            Button { isPresented = true } label: { Text(verbatim: "Import") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("formImportRoute.open")
            if let saved {
                Text(verbatim: Self.describe(saved))
                    .accessibilityIdentifier("formImportRoute.saved")
            }
        }
        .belloSheet(isPresented: $isPresented) {
            FormImportView(onSaved: { saved = $0 })
        }
    }

    private static func describe(_ saved: FormImportSaved) -> String {
        switch saved {
        case .form(let form): "form \(form.questions.count)"
        case .health(let version): "health v\(version)"
        }
    }
}
#endif
