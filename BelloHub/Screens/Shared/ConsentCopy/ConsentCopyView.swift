//
//  ConsentCopyView.swift
//  BelloHub
//

import SwiftUI

/// The signed copy of a consent by link (D188 12.4; canvas formularios-refino 12.4 and 13), as the PDF it is: what she
/// opens from the link's status and from Documents, and shares or prints from the system share sheet.
struct ConsentCopyView: View {
    @State private var viewModel: ConsentCopyViewModel

    init(viewModel: @autoclosure () -> ConsentCopyViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        content
            .navigationTitle(Text("consentCopy.navTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .task { await viewModel.loadAsync() }
            .onDisappear(perform: viewModel.close)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("consentCopy.loading")
        case .ready:
            if let pdf = viewModel.pdf {
                PDFDocumentView(data: pdf)
                    .ignoresSafeArea(edges: .bottom)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(verbatim: viewModel.copy?.title ?? ""))
                    .accessibilityIdentifier("consentCopy.pdf")
            }
        case .missing:
            EmptyState(icon: .document, title: "consentCopy.missing.title", message: "consentCopy.missing.message")
                .accessibilityIdentifier("consentCopy.missing")
                .centeredOnScreen()
        case .failed:
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text("clientProfile.error.message"),
                actions: [.primary(Text("formSend.tryAgain"), id: "consentCopy.retry", action: viewModel.load)]
            )
            .accessibilityIdentifier("consentCopy.failed")
            .centeredOnScreen()
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if viewModel.pdf != nil {
            ToolbarItem(placement: .secondaryAction) {
                Button(action: viewModel.printCopy) {
                    Label { Text("consentCopy.print") } icon: { Image(icon: .print) }
                }
                .accessibilityIdentifier("consentCopy.print")
            }
        }
        if let file = viewModel.shareFile {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: file.url) {
                    Image(icon: .share)
                }
                .accessibilityLabel(Text("consentCopy.share"))
                .accessibilityIdentifier("consentCopy.share")
            }
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    return NavigationStack {
        ConsentCopyView(viewModel: ConsentCopyViewModel(
            clientID: UUID(), consentID: UUID(), vault: vault, forms: nil, professionalName: "Maria",
            locale: Locale(identifier: "en"), timeZone: .current
        ))
    }
}
#endif
