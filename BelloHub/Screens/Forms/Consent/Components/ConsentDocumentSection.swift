//
//  ConsentDocumentSection.swift
//  BelloHub
//

import SwiftUI

/// Her own document as the consent (F5b, D227): "Choose a document" until there is one; then its name, how many pages
/// and how big, with View and Replace. While the iPhone draws the pages, a progress line; when it cannot, why.
struct ConsentDocumentSection: View {
    @Bindable var viewModel: ConsentEditorViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        Section {
            if viewModel.isDrawing {
                ProgressView { Text("consentEditor.document.drawing") }
                    .listRowBackground(Palette.surface)
                    .accessibilityIdentifier("consentEditor.document.drawing")
            } else if let attachment = viewModel.attachment {
                fileRow(attachment)
                actions
            } else {
                Button { viewModel.showsFileImporter = true } label: {
                    Label { Text("consentEditor.document.choose") } icon: { Image(icon: .paperclip) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("consentEditor.document.choose")
            }
        } header: {
            FieldHeader("consentEditor.document.title")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
        } footer: {
            footer
        }
    }

    private func fileRow(_ attachment: ConsentAttachment) -> some View {
        ListRowContent(title: Text(verbatim: attachment.fileName)) {
            IconTile(icon: .document, area: .forms)
        } details: {
            Text(verbatim: summary(attachment))
        }
        .listRowBackground(Palette.surface)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("consentEditor.document.file")
    }

    private var actions: some View {
        FittingRow(spacing: Spacing.sm, fillsWidth: true) {
            Button { viewModel.showsPages = true } label: {
                Text("consentEditor.document.view").frame(maxWidth: .infinity)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("consentEditor.document.view")
            Button { viewModel.showsFileImporter = true } label: {
                Text("consentEditor.document.replace").frame(maxWidth: .infinity)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("consentEditor.document.replace")
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: 0, trailing: 0))
    }

    @ViewBuilder
    private var footer: some View {
        if let problem = viewModel.attachProblem {
            note(Text(problem.message), color: Palette.coralText)
                .accessibilityIdentifier("consentEditor.document.error")
        } else if viewModel.attachment == nil, viewModel.textIssue != nil {
            note(Text("consentEditor.document.missing"), color: Palette.coralText)
                .accessibilityIdentifier("consentEditor.document.missing")
        } else {
            note(Text("consentEditor.document.hint"))
        }
    }

    /// "3 pages · 240 KB".
    private func summary(_ attachment: ConsentAttachment) -> String {
        let count = attachment.pages.count
        let pages = String(interface: LocalizedStringResource(
            "consentEditor.document.pages", defaultValue: "\(count) pages"
        ))
        let size = Int64(attachment.byteCount).formatted(.byteCount(style: .file).locale(locale))
        return "\(pages) · \(size)"
    }

    private func note(_ text: Text, color: Color = Palette.ink2) -> some View {
        text
            .font(Typography.footnote)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}
