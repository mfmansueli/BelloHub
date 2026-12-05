//
//  VisitLineRow.swift
//  BelloHub
//

import SwiftUI

/// One field of the visit's line (D163, R1 and R2): its dot and its words; a touch opens it in place, with its answer
/// under its name, and another touch closes it. Closed, it says what was answered or the first options in gray; the
/// ones needed to finalize say so in words and in amber.
struct VisitLineRow<Panel: View>: View {
    let name: String
    var value: String?
    /// The first options of an empty field, in gray.
    var hint: String?
    /// A line of its own under the answer ("Repeated from 1 Dec").
    var note: String?
    /// "needed" beside the name, while it is empty.
    var isRequired = false
    var isMissing = false
    var isRepeated = false
    /// Made a moment ago from this form: a chip says so.
    var isNew = false
    var isOpen = false
    /// Only she can read it; a locked record is only read.
    var isReadOnly = false
    var isLast = false
    let identifier: String
    /// The identifier of the "needed" mark.
    var markIdentifier: String?
    let onTap: () -> Void
    @ViewBuilder let panel: Panel

    @Environment(\.motionPolicy) private var policy
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    @Environment(\.controlSize) private var controlSize

    private var isFilled: Bool { value?.isEmpty == false }

    var body: some View {
        TimelineRow(dot: dot, isLast: isLast) {
            if isOpen {
                open.transition(MotionChange.rowTransition(policy: policy))
            } else if isReadOnly {
                words.accessibilityElement(children: .combine).accessibilityIdentifier(identifier)
            } else {
                Button(action: onTap) { words }
                    .buttonStyle(.belloRow)
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(Text("visitForm.row.hint"))
                    .accessibilityIdentifier(identifier)
            }
        }
    }

    private var dot: TimelineDot {
        if isOpen { return .open }
        if isMissing { return .needed }
        if isFilled { return isRepeated ? .repeated : .area(.clients) }
        return .hollow
    }

    // MARK: - Closed

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: name)
                .font(isFilled ? Typography.meta : Typography.bodyStrong)
                .foregroundStyle(isFilled ? Palette.ink2 : Palette.ink)
            if let value, isFilled {
                // Spoken without " · " and the isolate marks ("Today · 2:45 PM", a plan and its session).
                Text(spoken: value, locale: locale)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(Self.maxLines)
                if let note {
                    Text(spoken: note, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            } else if isMissing {
                Text("visitForm.row.needed").font(Typography.metaStrong).foregroundStyle(Palette.amberDeepText)
            } else if let hint, !hint.isEmpty {
                Text(spoken: hint, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: target, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    /// 56 pt in the treatment flow, used with gloves on (`.controlSize(.large)`, ReachSize.glove); 44 elsewhere.
    private var target: CGFloat { controlSize >= .large ? Spacing.gloveTarget : Spacing.touchTarget }

    /// A long note stays short on the line; opening it shows all of it.
    private static var maxLines: Int { 6 }

    // MARK: - Open

    private var open: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // The whole line closes it; the button is the part VoiceOver and Switch Control reach.
            openHeader
                .contentShape(Rectangle())
                .onTapGesture(perform: onTap)
            panel
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .belloCard()
        .environment(\.isOnMist, false)
    }

    /// At the accessibility sizes the chip and the arrow stand above the name, which keeps the card's whole width:
    /// beside them "Condição" broke inside the word (the same rule as `ListRowContent`).
    @ViewBuilder
    private var openHeader: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.sm) {
                    newBadge
                    Spacer(minLength: 0)
                    closeButton
                }
                openLabel
            }
        } else {
            HStack(alignment: .center, spacing: Spacing.sm) {
                openLabel
                newBadge
                closeButton
            }
        }
    }

    private var openLabel: some View {
        VisitFieldLabel(name: name, isRequired: isRequired, isMissing: isMissing, identifier: markIdentifier)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var newBadge: some View {
        if isNew { LabelBadge(text: Text("visitForm.row.new"), isQuiet: true) }
    }

    private var closeButton: some View {
        Button(action: onTap) {
            Image(icon: .chevronDown)
                .iconFont(13, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .rotationEffect(.degrees(180))
                .frame(width: target, height: target, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: name))
        .accessibilityHint(Text("visitForm.row.close"))
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        VisitLineRow(name: "Skin type", value: "Dry", identifier: "a", onTap: {}, panel: { EmptyView() })
        VisitLineRow(name: "Technique", hint: "Peeling, extraction, LED…", identifier: "b", onTap: {},
                     panel: { EmptyView() })
        VisitLineRow(name: "Anamnesis", isMissing: true, isLast: true, identifier: "c", onTap: {},
                     panel: { EmptyView() })
    }
    .padding()
    .background(MistBackdrop())
}
#endif
