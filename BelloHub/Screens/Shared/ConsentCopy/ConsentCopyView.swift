//
//  ConsentCopyView.swift
//  BelloHub
//

import SwiftUI

/// The signed copy of a consent by link (D188 12.4; canvas formularios-refino 12.4 and 13), as the PDF it is: what she
/// opens from the link's status and from Documents, and shares or prints from the system share sheet. In the client's
/// mist like every sheet of Documents (CV-DO7, D270); its title is the consent and the line under it says how and when
/// it was signed and on which version (#6), before the page itself. While it opens it shows the page's shape (CV-R5).
struct ConsentCopyView: View {
    @State private var viewModel: ConsentCopyViewModel
    @Environment(\.locale) private var locale

    init(viewModel: @autoclosure () -> ConsentCopyViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        content
            .onClientMist(viewModel.clientID)
            .navigationTitle(title)
            .navigationSubtitle(subtitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .task { await viewModel.loadAsync() }
            .onDisappear(perform: viewModel.close)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            Skeleton(height: 480, cornerRadius: Radius.card)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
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

    private var title: Text {
        if let copy = viewModel.copy { Text(verbatim: copy.title) } else { Text("consentCopy.navTitle") }
    }

    /// "Signed by link · Version 2 · text by Maria Beauty".
    private var subtitle: Text {
        guard let copy = viewModel.copy else { return Text(verbatim: "") }
        return Text(spoken: "\(copy.source) · \(copy.subtitle)", locale: locale)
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
