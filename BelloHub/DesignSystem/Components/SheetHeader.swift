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

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                title
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("sheetHeader.title")
                if let subtitle {
                    Text(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("sheetHeader.subtitle")
                }
            }
            Spacer(minLength: 0)
            // The system's round glass close button, as in a toolbar (BTN-1); the glyph frame plus the glass padding
            // keeps the 44 pt target.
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
        .padding(.horizontal, Spacing.gutter)
        .padding(.top, Spacing.md)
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
