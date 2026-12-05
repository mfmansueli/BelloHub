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
    /// One dot of a hidden word, growing with the text like the words do.
    @ScaledMetric(relativeTo: .body) private var dotSide: CGFloat = 5

    init(service: RecoveryKeyService, businessName: String, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: RecoveryKeyViewModel(
            service: service, businessName: businessName, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ScreenIntro("recoveryKey.subtitle")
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
        // No key blocks the reveal (a card); a face not recognized only asks her to try again (a line, D125).
        if let notice = viewModel.revealNotice {
            if notice == .noKey {
                InlineNotice(
                    style: .warning, title: "recoveryKey.error.noKey.title", message: "recoveryKey.error.noKey.message"
                )
                .accessibilityIdentifier("recoveryKey.revealError")
            } else {
                StatusLine(
                    title: Text("recoveryKey.error.notRecognized.title"),
                    text: Text("recoveryKey.error.notRecognized.message"), icon: .info
                )
                .accessibilityIdentifier("recoveryKey.revealError")
            }
        }
    }

    private var wordsCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(
                "recoveryKey.words.title",
                trailing: viewModel.isRevealed ? .none : .action(
                    Text(revealTitle), identifier: "recoveryKey.revealButton", isDisabled: viewModel.isRevealing,
                    perform: viewModel.reveal
                ),
                placement: .inline
            )
            wordsGrid
            if viewModel.isRevealed {
                Text("recoveryKey.words.revealedNote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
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
                    if cell.isMasked {
                        hiddenWord
                    } else {
                        Text(verbatim: cell.text).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Spacing.row)
                .frame(minHeight: Spacing.touchTarget)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: cell.spokenText(in: locale)))
                .accessibilityIdentifier("recoveryKey.word.\(cell.position)")
            }
        }
        .privacySensitive()
        .environment(\.layoutDirection, .leftToRight)
        .hiddenWhileCaptured()
    }

    /// The dots of a hidden word, drawn rather than typed. The system still exposes a text inside the cell on its own:
    /// "••••••" was read as six bullets, and a spoken label on it ("Word 1, hidden") is longer than the dots, so the
    /// audit took it for clipped text. The cell already says "Word 1, hidden".
    private var hiddenWord: some View {
        HStack(spacing: dotSide / 3) {
            ForEach(0..<RecoveryWordsPresentation.mask.count, id: \.self) { _ in
                Circle().frame(width: dotSide, height: dotSide)
            }
        }
        .foregroundStyle(Palette.ink)
        .accessibilityHidden(true)
    }

    private var exportRows: some View {
        ListCard(dividerInset: 72) {
            ShareLink(item: fileURL ?? URL(fileURLWithPath: "/dev/null")) {
                SettingsRow(icon: .download, area: .rest, title: Text("recoveryKey.saveToFiles"),
                        subtitle: Text("recoveryKey.saveToFiles.subtitle"))
            }
            .buttonStyle(.belloRow)
            .disabled(fileURL == nil)
            .accessibilityIdentifier("recoveryKey.saveToFilesButton")
            Button { viewModel.printKey(locale: locale) } label: {
                SettingsRow(icon: .print, area: .rest, title: Text("recoveryKey.print"))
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
