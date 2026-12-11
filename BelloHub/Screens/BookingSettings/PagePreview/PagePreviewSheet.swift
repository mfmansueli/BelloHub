//
//  PagePreviewSheet.swift
//  BelloHub
//

import SwiftUI
import WebKit

/// "See the whole page" (MR-BB11, BB11b, BB12, D280, D289): her real booking page in preview mode, in a sheet with
/// Close. The web page walks the client's own steps to the times and books nothing ("Preview: nothing is booked from
/// here." on each step). Offline it says so (BB16); the thumbnail under the sheet still shows her page. The native web
/// view of iOS 26: nothing here needs more than showing a page.
struct PagePreviewSheet: View {
    @State private var viewModel: PagePreviewViewModel
    @Environment(\.dismiss) private var dismiss

    init(create: @escaping @MainActor () async throws -> URL) {
        _viewModel = State(initialValue: PagePreviewViewModel(create: create))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(Text("bookingSettings.fullPreview.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("pagePreview.closeButton")
                    }
                }
        }
        .task { await viewModel.loadAsync() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("pagePreview.loading")
        case .ready(let url):
            VStack(spacing: 0) {
                StatusLine(text: Text("bookingSettings.fullPreview.banner"), icon: .info)
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.sm)
                    .accessibilityIdentifier("pagePreview.banner")
                WebView(url: url)
                    .accessibilityIdentifier("pagePreview.page")
            }
        case .offline:
            message(Text("bookingSettings.offline.fullPage"), retry: false)
        case .failed:
            message(Text("bookingSettings.fullPreview.failed"), retry: true)
        }
    }

    private func message(_ text: Text, retry: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            text.font(Typography.body).foregroundStyle(Palette.ink)
            Button(action: viewModel.load) { Text("common.tryAgain") }
                .buttonStyle(retry ? .belloSecondary : .belloTertiary)
                .accessibilityIdentifier("pagePreview.retryButton")
        }
        .padding(Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityIdentifier("pagePreview.message")
    }
}
