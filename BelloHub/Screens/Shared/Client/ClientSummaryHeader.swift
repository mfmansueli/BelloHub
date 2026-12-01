//
//  ClientSummaryHeader.swift
//  BelloHub
//

import SwiftUI

/// The compact top of every flow about one client (Record a visit, a visit's details, a correction, an export): her
/// avatar, her name and one "Important to know" line in the alert color, built by `ImportantToKnow` from the same
/// data as the record's card, so the two never disagree (D126): allergies, sensitivities, her marked fields and her
/// note, ending in "and N more" when they do not fit about two lines; VoiceOver reads all of it. With `onOpen` the
/// whole header is one button with a chevron that opens her record; without it (a flow that cannot leave) it is a
/// plain row. A client with nothing to
/// know shows no line, never an empty one.
///
/// `style: .card` stands alone on a card; `.embedded` is the first row of a card the flow already has.
/// `showsImportantCard` puts the record's whole "Important to know" card under the header instead of the line (the
/// visit form and the appointment, where she reads it before she starts, D142b).
struct ClientSummaryHeader: View {
    enum Style {
        case card
        case embedded
    }

    let name: String
    /// Her id, for the photo; nil shows the initials.
    let clientID: UUID?
    let important: ImportantToKnow
    var style = Style.card
    /// Opens the client's record; nil makes the header a plain row.
    var onOpen: (() -> Void)?
    /// The header's identifier; the line is `<identifier>.important`.
    var identifier = "clientSummary"
    var showsImportantCard = false

    @Environment(\.locale) private var locale

    private var line: String? { important.line(in: locale) }

    var body: some View {
        if showsImportantCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                header
                if !important.isEmpty {
                    ImportantNoteCard(important: important, identifier: "\(identifier).important")
                }
            }
        } else {
            header
        }
    }

    // MARK: - Parts

    private var header: some View {
        Group {
            if let onOpen {
                Button(action: onOpen) { content }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text("clientSummary.hint"))
            } else {
                content
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: spokenLabel))
        .accessibilityIdentifier(identifier)
    }

    private var content: some View {
        ListRowContent(title: Text(verbatim: name), accessories: onOpen == nil ? [] : [.chevron]) {
            PhotoAvatar(name: name, ownerID: clientID, size: IconTile.side)
        } details: {
            if let line, !showsImportantCard { importantLine(line) }
        }
        .padding(style == .card ? Spacing.md : 0)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .modifier(CardIfNeeded(isCard: style == .card))
        .contentShape(Rectangle())
    }

    /// The alert mark and the words, in `coralText` (AA on the card and on the screen, `PaletteContrastTests`).
    private func importantLine(_ line: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Image(icon: .alert)
                .iconFont(12, weight: .semibold)
                .accessibilityHidden(true)
            Text(verbatim: line)
                .font(Typography.metaStrong)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.coralText)
        .accessibilityIdentifier("\(identifier).important")
    }

    /// "Marina Costa. Important to know: Allergies: Fragrance": the title says what the alert mark shows, and
    /// VoiceOver hears everything, also what the line leaves out ("and 2 more").
    private var spokenLabel: String {
        guard !showsImportantCard, let line = important.fullLine(in: locale) else { return name }
        let title = LocalizedStringResource("clientProfile.important.title").resolved(in: locale)
        return "\(name). \(title): \(line)"
    }
}

/// The card around the header when it stands alone.
private struct CardIfNeeded: ViewModifier {
    let isCard: Bool

    func body(content: Content) -> some View {
        if isCard { content.belloCard() } else { content }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        ClientSummaryHeader(
            name: "Marina Costa", clientID: nil,
            important: ImportantToKnow(allergies: ["Fragrance"], sensitivities: ["Acids over 20%"], note: nil),
            onOpen: {}
        )
        ClientSummaryHeader(
            name: "Ana Paula Ribeiro", clientID: nil,
            important: ImportantToKnow(allergies: [], sensitivities: [], note: nil), onOpen: {}
        )
        ClientSummaryHeader(
            name: "Lia Andrade", clientID: nil,
            important: ImportantToKnow(allergies: ["Latex"], sensitivities: [], note: nil), style: .embedded
        )
        .padding(Spacing.md)
        .belloCard()
    }
    .padding()
    .background(Palette.bg)
}
#endif
