//
//  RecoveryKeyContentView.swift
//  BelloHub
//

import SwiftUI

/// The optional backup key (D63): the 12 words, masked until "Show with Face ID", and Save to Files and Print once
/// revealed. Nothing asks her to confirm she saved them: her key travels with her iCloud Keychain, and these words are
/// only for an iPhone that cannot get it from there. The words are marked privacy-sensitive, so the system hides them
/// in the app switcher, and they never go to the pasteboard.
struct RecoveryKeyContentView: View {
    @State private var viewModel: RecoveryKeyViewModel
    @State private var fileURL: URL?

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    init(service: RecoveryKeyService, businessName: String, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: RecoveryKeyViewModel(
            service: service, businessName: businessName, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("recoveryKey.subtitle").font(Typography.body).foregroundStyle(Palette.ink2)
                notices
                wordsCard
                if viewModel.isRevealed { exportRows }
                whyItMatters
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("recoveryKey.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear(perform: viewModel.clear)
    }

    // MARK: - Sections

    @ViewBuilder
    private var notices: some View {
        if let notice = viewModel.revealNotice {
            InlineNotice(
                style: .warning,
                title: notice == .noKey ? "recoveryKey.error.noKey.title" : "recoveryKey.error.notRecognized.title",
                message: notice == .noKey
                    ? "recoveryKey.error.noKey.message" : "recoveryKey.error.notRecognized.message"
            )
            .accessibilityIdentifier("recoveryKey.revealError")
        }
    }

    private var wordsCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            // The title and "Show with Face ID" share the line only while both fit whole (ROW-1).
            LabelValueLayout(spacing: Spacing.sm) {
                Text("recoveryKey.words.title").font(Typography.section).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !viewModel.isRevealed {
                    Button(action: viewModel.reveal) { Text(revealTitle) }
                        .buttonStyle(.belloLink)
                        .disabled(viewModel.isRevealing)
                        .accessibilityIdentifier("recoveryKey.revealButton")
                }
            }
            wordsGrid
            Text(viewModel.isRevealed ? "recoveryKey.words.revealedNote" : "recoveryKey.words.maskedNote")
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
        .padding(Spacing.md)
        .belloCard()
    }

    /// Two columns up to the default size, one above it, so a word is never cut or shrunk: the accessibility audit
    /// flags a one-line word as clippable, and a shrunk word is hard to copy. Three columns left about 54 pt for the
    /// word, and an eight-letter word ("mountain") was cut at the default size.
    private var wordsGrid: some View {
        let count = typeSize > .large ? 1 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.sm), count: count)
        return LazyVGrid(columns: columns, spacing: Spacing.sm) {
            ForEach(viewModel.cells) { cell in
                HStack(spacing: Spacing.sm) {
                    Text(verbatim: "\(cell.position)").font(Typography.meta).foregroundStyle(Palette.ink2)
                    Text(verbatim: cell.text).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Spacing.row)
                .frame(minHeight: Spacing.touchTarget)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("recoveryKey.word.\(cell.position)")
            }
        }
        .privacySensitive()
        .environment(\.layoutDirection, .leftToRight)
        .hiddenWhileCaptured()
    }

    private var exportRows: some View {
        ListCard(dividerInset: 72) {
            ShareLink(item: fileURL ?? URL(fileURLWithPath: "/dev/null")) {
                MoreRow(icon: .download, tint: .sage, title: Text("recoveryKey.saveToFiles"),
                        subtitle: Text("recoveryKey.saveToFiles.subtitle"))
            }
            .buttonStyle(.plain)
            .disabled(fileURL == nil)
            .accessibilityIdentifier("recoveryKey.saveToFilesButton")
            Button { viewModel.printKey(locale: locale) } label: {
                MoreRow(icon: .print, tint: .peach, title: Text("recoveryKey.print"),
                        subtitle: Text("recoveryKey.print.subtitle"))
            }
            .accessibilityIdentifier("recoveryKey.printButton")
        }
        .onAppear { fileURL = viewModel.prepareFile(locale: locale) }
    }

    private var whyItMatters: some View {
        SettingsSection(title: "recoveryKey.why.title") {
            Text("recoveryKey.why.message").font(Typography.body).foregroundStyle(Palette.ink2)
        }
    }

    private var revealTitle: LocalizedStringKey {
        switch viewModel.biometryKind {
        case .faceID: "recoveryKey.reveal.faceID"
        case .touchID: "recoveryKey.reveal.touchID"
        case .opticID: "recoveryKey.reveal.opticID"
        case .passcodeOnly: "recoveryKey.reveal.passcode"
        }
    }
}
