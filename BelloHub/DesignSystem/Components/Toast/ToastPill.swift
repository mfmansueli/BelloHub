//
//  ToastPill.swift
//  BelloHub
//

import SwiftUI

/// The toast: one opaque pill near the bottom of the screen, as wide as its words, that answers what she just did, with
/// at most one button.
///
/// A custom component because iOS 26 has no public toast, snackbar or transient banner for apps: `.alert` and
/// `.confirmationDialog` block and need a tap, TipKit teaches instead of answering, and a local notification would
/// reach the lock screen (docs/plans/toasts.md section 1.1). Everything around it stays native.
///
/// Generic: it knows nothing of the service that decides when it shows (`ToastHost` does). Identifiers
/// `toast.message.<kind>` on the words and `toast.action` on the button, never on a container. At accessibility text
/// sizes, or when a long button would leave the words a narrow column, the words get the whole width and the button
/// goes under them, trailing.
struct ToastPill: View {
    /// The kind's round icon; one per `ToastKind`.
    enum Glyph: String, CaseIterable, Sendable {
        case done
        case sent
        case waiting
        case problem
        case working
    }

    let glyph: Glyph
    /// Already localized; never a client's name or anything from a record (D76).
    let message: String
    var actionTitle: String?
    /// `toast` in the app; the Design Catalog's samples use their own so a live toast is never confused with them.
    var identifierPrefix = "toast"
    var onAction: () -> Void = {}
    var onDismiss: () -> Void = {}
    /// False for a pill that stays until what it says is fixed (a draft that did not save): no swipe moves it.
    var canSwipeAway = true
    /// VoiceOver focus arrived on the toast (true) or left it (false).
    var onFocusChange: (Bool) -> Void = { _ in }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isStaticRendering) private var isStaticRendering
    /// The narrowest column the words keep beside a button; narrower, the button goes under them.
    @ScaledMetric(relativeTo: .subheadline) private var minimumWordsWidth: CGFloat = 140
    @AccessibilityFocusState private var focus: Element?
    @State private var dragOffset: CGFloat = 0

    static let maxWidth: CGFloat = 560
    static let minHeight: CGFloat = 46
    /// How far down she drags before letting go dismisses it.
    static let dismissDistance: CGFloat = 24

    private enum Element: Hashable {
        case message
        case action
    }

    var body: some View {
        layout
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: Self.minHeight)
            .background(ToastPalette.fill, in: shape)
            .overlay { shape.strokeBorder(ToastPalette.rim, lineWidth: 1).accessibilityHidden(true) }
            .belloElevation(.e2, cornerRadius: Radius.toast)
            .frame(maxWidth: Self.maxWidth)
            .contentShape(shape)
            // A toast with a button ignores taps on its words: a tap meant for the button beneath never throws an
            // Undo away. A swipe down dismisses any toast.
            .onTapGesture { if actionTitle == nil { onDismiss() } }
            .offset(y: dragOffset)
            .gesture(swipeDown, isEnabled: canSwipeAway)
            .accessibilityElement(children: .contain)
            .onChange(of: focus) { _, element in onFocusChange(element != nil) }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.toast, style: .continuous)
    }

    /// The button sits beside the words while they keep a readable column, and under them otherwise: always at the
    /// accessibility sizes, and below them when a long button leaves the words too little room (German "Erneut
    /// versuchen" at xxxLarge on an SE left them 70 pt, and "Angaben" broke inside the word; SNAP-1's snapshots).
    @ViewBuilder
    private var layout: some View {
        if actionTitle == nil {
            beside
        } else if typeSize.isAccessibilitySize {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                oneLine
                beside
                stacked
            }
        }
    }

    private var stacked: some View {
        VStack(alignment: .trailing, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.sm) {
                ToastGlyph(glyph: glyph).id(glyph)
                words.frame(maxWidth: .infinity, alignment: .leading)
            }
            actionButton
        }
    }

    /// Words and button on one line, each at its own width, as drawn (14D, 14F).
    private var oneLine: some View {
        HStack(spacing: Spacing.sm) {
            ToastGlyph(glyph: glyph).id(glyph)
            words.fixedSize(horizontal: true, vertical: false)
            actionButton
        }
    }

    /// The words wrap beside the button, at least as wide as the narrowest column. Both limits are the same: with only
    /// an ideal width, short words made the row narrower than its ideal, so it fit while measured and not while placed,
    /// and the pill, as tall as one line, cut the words of the two-line layout.
    private var beside: some View {
        HStack(spacing: Spacing.sm) {
            ToastGlyph(glyph: glyph).id(glyph)
            if actionTitle == nil {
                words
            } else {
                words.frame(minWidth: minimumWordsWidth, idealWidth: minimumWordsWidth, alignment: .leading)
            }
            actionButton
        }
    }

    /// The words never break mid-word and are never cut: they wrap. The copy rule (at most 40 characters in English)
    /// keeps the pill under a third of the screen at AX5, which `ToastCatalogUITests` checks.
    private var words: some View {
        Text(verbatim: message)
            .font(Typography.metaStrong)
            .foregroundStyle(ToastPalette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("\(identifierPrefix).message.\(glyph.rawValue)")
            .focusTarget($focus, equals: .message, unless: isStaticRendering)
            .accessibilityAction(.escape, onDismiss)
    }

    /// An underlined word in the words' own color, as drawn (14D, 14F), in a 44 pt target: the toast's alone, so it is
    /// not a `BelloButtonStyle` variant.
    @ViewBuilder
    private var actionButton: some View {
        if let actionTitle {
            Button(action: onAction) {
                Text(verbatim: actionTitle)
                    .font(Typography.metaStrong)
                    .underline()
                    .foregroundStyle(ToastPalette.ink)
                    .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .accessibilityIdentifier("\(identifierPrefix).action")
            .focusTarget($focus, equals: .action, unless: isStaticRendering)
            .accessibilityAction(.escape, onDismiss)
        }
    }

    private var swipeDown: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in dragOffset = max(0, value.translation.height) }
            .onEnded { value in
                if value.translation.height > Self.dismissDistance {
                    onDismiss()
                } else {
                    dragOffset = 0
                }
            }
    }
}

private extension View {
    /// `.accessibilityFocused`, left out while the pill is drawn into a picture (`isStaticRendering`), where it would
    /// take the words out of the drawing.
    @ViewBuilder
    func focusTarget<Value: Hashable>(
        _ binding: AccessibilityFocusState<Value?>.Binding, equals value: Value, unless isStatic: Bool
    ) -> some View {
        if isStatic {
            self
        } else {
            accessibilityFocused(binding, equals: value)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ToastPill(glyph: .done, message: "Archived", actionTitle: "Undo")
        ToastPill(glyph: .sent, message: "Approved · the client gets an email")
        ToastPill(glyph: .waiting, message: "Saved · it goes out when you're online")
        ToastPill(glyph: .problem, message: "Couldn't save that change", actionTitle: "Try again")
        ToastPill(glyph: .working, message: "Preparing your export…")
    }
    .padding(Spacing.gutter)
    .background(Palette.bg)
}
