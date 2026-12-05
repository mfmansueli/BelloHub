//
//  SheetHeader.swift
//  BelloHub
//

import SwiftUI

/// Title, optional subtitle and a close button for the content of a native sheet. The system draws
/// the handle and the corner radius (`presentationDetents`, `presentationDragIndicator`).
struct SheetHeader<CloseQuestion: ViewModifier>: View {
    let title: Text
    var subtitle: LocalizedStringKey?
    let closeLabel: LocalizedStringKey
    /// Goes on the close button, so a UI test can find it without its translated label.
    var closeIdentifier: String?
    /// What the close button asks before closing (an editor's "Discard your changes?"). It goes on the button itself,
    /// so the question opens from it (`anchoredConfirmation`), not from the middle of the header.
    let closeQuestion: CloseQuestion
    let onClose: () -> Void

    init(
        title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, closeLabel: LocalizedStringKey,
        closeIdentifier: String? = nil, closeQuestion: CloseQuestion, onClose: @escaping () -> Void
    ) {
        self.init(
            titleText: Text(title), subtitle: subtitle, closeLabel: closeLabel, closeIdentifier: closeIdentifier,
            closeQuestion: closeQuestion, onClose: onClose
        )
    }

    /// For a title with an argument ("Question 2"), which a key cannot carry.
    init(
        titleText: Text, subtitle: LocalizedStringKey? = nil, closeLabel: LocalizedStringKey,
        closeIdentifier: String? = nil, closeQuestion: CloseQuestion, onClose: @escaping () -> Void
    ) {
        self.title = titleText
        self.subtitle = subtitle
        self.closeLabel = closeLabel
        self.closeIdentifier = closeIdentifier
        self.closeQuestion = closeQuestion
        self.onClose = onClose
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At the accessibility sizes the title goes under the close button, as under a navigation bar: beside it German
        // "hinzufügen" and "Dokument" broke inside the word on an SE.
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    closeButton.frame(maxWidth: .infinity, alignment: .trailing)
                    words
                }
            } else {
                HStack(alignment: .top, spacing: Spacing.row) {
                    words
                    closeButton
                }
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.top, Spacing.md)
    }

    /// It takes all the room beside the button and all the lines it needs: in a frame as tight as its own measure an
    /// Arabic title was cut with an ellipsis, at the default size too.
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            title
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("sheetHeader.title")
            if let subtitle {
                Text(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("sheetHeader.subtitle")
            }
        }
    }

    /// The system's round glass close button, as in a toolbar (BTN-1); the glyph frame plus the glass padding keeps the
    /// 44 pt target.
    private var closeButton: some View {
        Button(action: onClose) {
            Image(icon: .close)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink)
                .frame(width: Spacing.lg, height: Spacing.lg)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
        .accessibilityLabel(closeLabel)
        // The glyph stops growing at AX3 (`IconMetrics`): a long press shows it with its name in the large HUD.
        .accessibilityShowsLargeContentViewer()
        // Escape closes the sheet from a hardware keyboard (Full Keyboard Access), like a toolbar Cancel.
        .keyboardShortcut(.cancelAction)
        .accessibilityIdentifier(closeIdentifier ?? "")
        .modifier(closeQuestion)
    }
}

extension SheetHeader where CloseQuestion == EmptyModifier {
    /// A header whose close button closes at once.
    init(
        title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, closeLabel: LocalizedStringKey,
        closeIdentifier: String? = nil, onClose: @escaping () -> Void
    ) {
        self.init(
            title: title, subtitle: subtitle, closeLabel: closeLabel, closeIdentifier: closeIdentifier,
            closeQuestion: EmptyModifier(), onClose: onClose
        )
    }
}
