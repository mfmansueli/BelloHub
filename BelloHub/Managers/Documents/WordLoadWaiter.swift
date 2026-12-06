//
//  WordLoadWaiter.swift
//  BelloHub
//

import WebKit

/// Waits for `WordDocumentRenderer`'s web view to finish (or fail) loading, as one async call, and refuses every
/// navigation after the first, so a link inside the document never opens anything.
@MainActor
final class WordLoadWaiter: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<Bool, Never>?
    private var finished: Bool?
    private var hasStarted = false

    func waitForLoad(timeout: Duration) async -> Bool {
        if let finished { return finished }
        let timer = Task { [weak self] in
            try? await Task.sleep(for: timeout)
            self?.finish(false)
        }
        defer { timer.cancel() }
        return await withCheckedContinuation { continuation in
            if let finished {
                continuation.resume(returning: finished)
            } else {
                self.continuation = continuation
            }
        }
    }

    private func finish(_ result: Bool) {
        guard finished == nil else { return }
        finished = result
        continuation?.resume(returning: result)
        continuation = nil
    }

    // WKNavigationDelegate is a main-actor protocol, so these run on the main actor like the rest of the class.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        finish(true)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        finish(false)
    }

    func webView(
        _ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error
    ) {
        finish(false)
    }

    func webView(
        _ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction
    ) async -> WKNavigationActionPolicy {
        // The document itself loads once; anything after that would be a link she tapped or a redirect.
        guard !hasStarted else { return .cancel }
        hasStarted = true
        return .allow
    }
}
