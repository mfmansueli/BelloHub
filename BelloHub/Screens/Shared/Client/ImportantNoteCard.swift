//
//  ImportantNoteCard.swift
//  BelloHub
//

import SwiftUI

/// "Important to know": the allergies, what she registered as sensitive, her marked fields and the private note, at
/// the top of the record because they are what she must not forget before the client sits down. The parts come from
/// `ImportantToKnow`, the same rule the compact client header of every flow reads (D126). A level-3 notice in the
/// alert tone (`StatusPalette.attention`, the compact header's line color), as the canvas draws it (D142a): the mark
/// beside the title, each line in body text with its label strong and her words regular, the note last. The record
/// shows it under the hero; the visit form and the appointment show it under their client header
/// (`ClientSummaryHeader(showsImportantCard:)`), right above "Before you start".
struct ImportantNoteCard: View {
    let important: ImportantToKnow
    var identifier = "clientProfile.important"
    @Environment(\.locale) private var locale

    private let tone = StatusPalette.attention

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            Image(icon: .alert)
                .iconFont(17, weight: .semibold)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("clientProfile.important.title")
                    .font(Typography.bodyStrong)
                    .accessibilityAddTraits(.isHeader)
                ForEach(important.parts, id: \.self) { part in
                    Text(ImportantToKnow.attributed(of: part, in: locale))
                        .font(Typography.body)
                        .fixedSize(horizontal: false, vertical: true)
                        // Her words are isolated on screen; VoiceOver and braille get the line without the marks.
                        .accessibilityLabel(Text(spoken: ImportantToKnow.text(of: part, in: locale), locale: locale))
                }
            }
        }
        .foregroundStyle(tone.foreground)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .background(tone.background, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}

#Preview {
    ImportantNoteCard(important: ImportantToKnow(
        allergies: ["Fragrance"], sensitivities: ["Acids over 20%"],
        note: "Sensitive skin, prefers fragrance-free products"
    ))
    .padding()
}
