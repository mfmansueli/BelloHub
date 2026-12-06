//
//  FormImportPlaceholderSheet.swift
//  BelloHub
//

import SwiftUI

/// The door "From your own form" until its import lands (F5: scan, photo, PDF or Word turned into questions on the
/// iPhone, docs/plans/forms-documents-2026-12.md section F). It holds the door's place on the Forms screen and says
/// what is coming, so the card is the one the canvas draws; F5 replaces it with the import.
struct FormImportPlaceholderSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            EmptyState(icon: .sparkle, title: "formImport.soon.title", message: "formImport.soon.message")
                .accessibilityIdentifier("formImport.soon")
                .centeredOnScreen()
                .onClientMist(nil)
                .navigationTitle(Text("formsStart.ownForm"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("formImport.close")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
