//
//  FormTestRequestCard.swift
//  BelloHub
//

import SwiftUI

/// A photo or file request in the test (D188, E), drawn as the client's page asks for it: what for, how many, how to
/// take them (D199), the tips when she turned them on, and the places to take or add each one, which do nothing here.
/// Nothing is taken or sent in a test, and the line under says so.
struct FormTestRequestCard: View {
    let question: PublicForm.Question
    @Environment(\.locale) private var locale

    private var isPhoto: Bool { question.kind == .photoRequest }
    private var count: Int {
        isPhoto ? question.photo?.count ?? 1 : question.file?.count ?? 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(verbatim: summary)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            if isPhoto, let details = question.photo?.details {
                // Her words, as the page shows them under the title (D199).
                Text(verbatim: details)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("formTest.request.details")
            }
            if isPhoto, question.photo?.showsTips ?? true {
                StatusLine(text: Text("formTest.request.tips"), icon: .info)
            }
            if isPhoto {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                    ForEach(0..<count, id: \.self) { _ in
                        PhotoAddTile(icon: .camera, title: Text("formTest.request.take"))
                    }
                }
                .disabled(true)
            } else {
                Label { Text("formTest.request.addFile") } icon: { Image(icon: .paperclip) }
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                    .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                Text("formTest.request.fileTypes")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
            StatusLine(text: Text("formTest.request.nothingSent"), icon: .lock)
                .accessibilityIdentifier("formTest.request.nothingSent")
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formTest.request")
    }

    /// "Before · 3 photos" or "Up to 2 files".
    private var summary: String {
        guard isPhoto else { return FormsWording.fileCount(count).resolved(in: locale) }
        return [
            (question.photo?.purpose ?? .before).title.resolved(in: locale),
            FormsWording.photoCount(count).resolved(in: locale)
        ].joined(separator: " · ")
    }
}
