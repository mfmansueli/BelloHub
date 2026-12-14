//
//  DocumentViewer.swift
//  BelloHub
//

import SwiftUI
import UniformTypeIdentifiers

/// A kept file or paper, full screen ("Open", A23e): the picture or the PDF as large as the screen holds, read from
/// memory (nothing is written to disk to show it), with Share in the corner for Files, Preview or Print. A file the
/// iPhone cannot draw shows its name and still shares.
struct DocumentViewer: View {
    let document: ConsentDocument
    let title: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.bg)
                .navigationTitle(Text(verbatim: title))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("documentViewer.close")
                    }
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: SharedDocument(document: document), preview: SharePreview(title)) {
                            Label { Text("shareLink.share") } icon: { Image(icon: .share) }
                        }
                        .accessibilityIdentifier("documentViewer.share")
                    }
                }
        }
        .accessibilityIdentifier("documentViewer")
    }

    @ViewBuilder
    private var content: some View {
        if document.kind == .photo || UTType(document.contentType)?.conforms(to: .image) == true {
            DataImage(data: document.data, contentMode: .fit)
                .padding(Spacing.gutter)
                .accessibilityLabel(Text(verbatim: title))
        } else if UTType(document.contentType)?.conforms(to: .pdf) == true {
            PDFDocumentView(data: document.data)
                .accessibilityLabel(Text(verbatim: title))
        } else {
            VStack(spacing: Spacing.md) {
                Image(icon: .document).iconFont(44).foregroundStyle(Palette.ink2).accessibilityHidden(true)
                Text(verbatim: document.fileName ?? title)
                    .font(Typography.body).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Spacing.gutter)
        }
    }
}

#if DEBUG
#Preview {
    DocumentViewer(
        document: ConsentDocument(kind: .file, fileName: "report.txt", contentType: "public.plain-text", data: Data()),
        title: "Blood test"
    )
}
#endif
