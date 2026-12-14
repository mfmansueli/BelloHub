//
//  DocumentDetailSheet.swift
//  BelloHub
//

import SwiftUI

/// The read-only detail of a kept paper, file or patch test (#7, #8, A23e, A23f, D305), in the client's mist (D270):
/// what it is, its facts as rows, the document itself with "Open" (`DocumentViewer`, full screen, Share in its
/// corner), and for a patch test with a reaction the live line that says it is at the top of the record (CV-DO6).
/// "Edit" in the corner opens its editor; nothing is changed here.
struct DocumentDetailSheet: View {
    let detail: DocumentDetail
    let clientID: UUID
    let formatters: Formatters
    let onEdit: () -> Void

    @State private var isViewing = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    DocumentDetailFacts(detail: detail, formatters: formatters)
                    if let document = detail.document {
                        ConsentDocumentPreview(document: document)
                        Button { isViewing = true } label: {
                            Label { Text("documentDetail.open") } icon: { Image(icon: .document) }
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("documentDetail.open")
                        .belloFullScreenCover(isPresented: $isViewing) {
                            DocumentViewer(document: document, title: title)
                        }
                    }
                }
                .padding(Spacing.gutter)
            }
            .onClientMist(clientID)
            .navigationTitle(Text(verbatim: title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("documentDetail.close")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(action: edit) { Text("clientProfile.edit") }
                        .accessibilityIdentifier("documentDetail.edit")
                }
            }
        }
        .accessibilityIdentifier("documentDetail.\(detail.id)")
    }

    private var title: String {
        switch detail {
        case .paper(let record): ClientDocumentWording.title(of: .consent(record), locale: locale)
        case .file(let file): ClientDocumentWording.title(of: .file(file), locale: locale)
        case .patchTest: LocalizedStringResource("clientRecord.documents.patchTest").resolved(in: locale)
        }
    }

    /// The editor opens once this sheet is gone, so the two never stack.
    private func edit() {
        dismiss()
        onEdit()
    }
}
