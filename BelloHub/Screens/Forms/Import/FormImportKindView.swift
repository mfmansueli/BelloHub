//
//  FormImportKindView.swift
//  BelloHub
//

import SwiftUI

/// "What is it?" (canvas 12.1): the file she brought (its name, pages and lines read), then three choices: her health
/// form (free), a form of her questions, or a consent the client signs by link. Continue builds the questions.
struct FormImportKindView: View {
    @Bindable var viewModel: FormImportViewModel
    let onConsent: (FormReadText) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                if let read = viewModel.read { fileCard(read) }
                SectionHeader("formImport.kind.title")
                VStack(spacing: Spacing.sm) {
                    ForEach(viewModel.kinds) { kind in
                        ChoiceCard(
                            title: Text(kind.title), subtitle: Text(kind.detail),
                            badge: viewModel.showsPro(kind)
                                ? LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) : nil,
                            isSelected: viewModel.kind == kind, identifier: "formImport.kind.\(kind.rawValue)"
                        ) { viewModel.kind = kind }
                    }
                }
                if let message = viewModel.errorMessage {
                    InlineNotice(style: .warning, title: Text(verbatim: message))
                        .accessibilityIdentifier("formImport.kind.error")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.sm)
        }
        .background(Palette.bg)
        .navigationTitle(Text("formImport.title"))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) { continueBar }
    }

    private func fileCard(_ read: FormReadText) -> some View {
        HStack(spacing: Spacing.sm) {
            IconTile(icon: read.fileName == nil ? .image : .document, area: read.fileName == nil ? .clients : .agenda)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: read.fileName ?? LocalizedStringResource("formImport.read.scan").resolved(in: locale))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                Text(verbatim: FormImportWording.readSummary(read, locale: locale))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formImport.file")
    }

    /// The bar above Continue while it builds (C10). While Apple Intelligence checks, the part that takes time,
    /// Continue becomes Stop: the same button, the screen's one primary action.
    private var continueBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if let progress = viewModel.buildProgress {
                    TaskProgressBar(
                        label: Text(FormImportWording.progress(progress)), fraction: progress.fraction,
                        identifier: "formImport.buildProgress"
                    )
                }
                if viewModel.buildProgress?.stage == .resolving {
                    Button(action: viewModel.cancelBuilding) { Text("formImport.progress.stop") }
                        .buttonStyle(.belloPrimary)
                        .accessibilityIdentifier("formImport.buildProgress.stop")
                } else {
                    Button(action: proceed) { Text("formImport.continue") }
                        .buttonStyle(.belloPrimary)
                        .disabled(viewModel.kind == nil || viewModel.isBuilding)
                        .accessibilityIdentifier("formImport.continueButton")
                }
            }
        }
    }

    private func proceed() {
        if viewModel.kind == .consent, let read = viewModel.read {
            onConsent(read)
        } else {
            viewModel.proceed()
        }
    }
}
