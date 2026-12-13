//
//  ClientDocumentRow.swift
//  BelloHub
//

import SwiftUI

/// One document of the client (A23a, CV-DO1): its kind's icon (D188 H3), what it is and one line that says how it came
/// (`ClientDocumentWording`). On file no row has a chip (#11); a dot on the icon marks what came and is not opened.
/// A waiting link has its one action at its end: "Remind" while it opens, "Send again" once it ended, its line saying
/// "Expired <day>" (no chip: the line already says it, and the chip broke its word beside the end at large text).
/// One element for VoiceOver; the end action is its custom action too.
struct ClientDocumentRow: View {
    /// The action at the end of a waiting link's row.
    enum End {
        case remind(() -> Void)
        case sendAgain(() -> Void)
    }

    let document: ClientDocument
    let title: String
    let line: String
    var isNew = false
    var end: End?
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    private var identifier: String { "clientRecord.documents.\(document.id)" }

    var body: some View {
        if let end {
            // The line's words are measured too ("Kedaluwarsa 29 Sep"): the end goes under before any of them breaks.
            // The row's own padding on both sides counts too, or the end stays beside a word that no longer fits.
            RowWithEnd(title: "\(title) \(line)", leadingWidth: IconTile.side + Spacing.row + Spacing.md * 2) {
                openButton(showsChevron: false)
            } end: {
                endButton(end)
            }
            .padding(.trailing, Spacing.md)
            .accessibilityElement(children: .combine)
            .accessibilityAction(named: endWords(end)) { perform(end) }
            .accessibilityValue(newWords)
            .accessibilityIdentifier(identifier)
        } else {
            openButton(showsChevron: true)
                .accessibilityElement(children: .combine)
                .accessibilityValue(newWords)
                .accessibilityIdentifier(identifier)
        }
    }

    private func openButton(showsChevron: Bool) -> some View {
        Button(action: onOpen) {
            ListRowContent(
                title: Text(verbatim: title), titleWords: title, accessories: showsChevron ? [.chevron] : []
            ) {
                IconTile(icon: document.kind.icon, area: .forms)
                    .overlay(alignment: .topTrailing) {
                        if isNew { UnreadDot().offset(x: 3, y: -3) }
                    }
            } details: {
                Text(spoken: line, locale: locale)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
    }

    /// The dot, said: "To see" on the combined element, where VoiceOver reads it.
    private var newWords: Text {
        isNew ? Text("clientRecord.timeline.toSee") : Text(verbatim: "")
    }

    private func endButton(_ end: End) -> some View {
        Button { perform(end) } label: { Text(endWords(end)) }
            .buttonStyle(.belloLink)
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("\(identifier).\(endName(end))")
    }

    private func endWords(_ end: End) -> LocalizedStringResource {
        switch end {
        case .remind: "clientRecord.documents.remind"
        case .sendAgain: "clientRecord.documents.sendAgain"
        }
    }

    private func endName(_ end: End) -> String {
        switch end {
        case .remind: "remind"
        case .sendAgain: "sendAgain"
        }
    }

    private func perform(_ end: End) {
        switch end {
        case .remind(let action), .sendAgain(let action): action()
        }
    }
}
