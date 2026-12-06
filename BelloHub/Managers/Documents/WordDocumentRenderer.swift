//
//  WordDocumentRenderer.swift
//  BelloHub
//

import UniformTypeIdentifiers
import WebKit

/// Turns a Word file into a PDF in memory (plan section F3): WebKit shows the document off screen, the same way Quick
/// Look and Mail show it, and `createPDF` prints what it shows. Nothing is written to disk; the web view never loads
/// anything from the network (no base URL, no JavaScript) and is let go after each file.
@MainActor
final class WordDocumentRenderer {
    /// How long WebKit gets to lay a document out before the file counts as unreadable.
    static let timeout: Duration = .seconds(15)

    init() {}

    /// The PDF of the document, or nil when WebKit cannot show it.
    func pdf(from data: Data, type: UTType) async -> Data? {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 612, height: 792), configuration: configuration)
        let loader = WordLoadWaiter()
        webView.navigationDelegate = loader
        let mime = type.preferredMIMEType ?? "application/octet-stream"
        webView.load(data, mimeType: mime, characterEncodingName: "utf-8",
                     baseURL: URL(fileURLWithPath: NSTemporaryDirectory()))
        guard await loader.waitForLoad(timeout: Self.timeout) else { return nil }
        return try? await webView.pdf(configuration: WKPDFConfiguration())
    }
}
