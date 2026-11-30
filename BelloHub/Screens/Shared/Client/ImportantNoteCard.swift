//
//  ImportantNoteCard.swift
//  BelloHub
//

import SwiftUI

/// "Important to know": the allergies, what she registered as sensitive, her marked fields and the private note, at
/// the top of the record because they are what she must not forget before the client sits down. The parts come from
/// `ImportantToKnow`, the same rule the compact client header of every flow reads (D126). On a rose wash, so its text
/// is `roseDeepText` (`roseText` is 4.49:1 there).
struct ImportantNoteCard: View {
    let important: ImportantToKnow
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(spacing: Spacing.sm) {
                Image(icon: .alert)
                    .iconFont(15, weight: .semibold)
                    .accessibilityHidden(true)
                Text("clientProfile.important.title")
                    .font(Typography.metaStrong)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(important.parts, id: \.self) { part in
                Text(verbatim: ImportantToKnow.text(of: part, in: locale))
                    .font(font(of: part))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Palette.roseDeepText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .background(Palette.roseWash, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientProfile.important")
    }

    /// Allergies first and largest; the rest a step down, the note as body text.
    private func font(of part: ImportantToKnow.Part) -> TypographyToken {
        switch part {
        case .allergies: Typography.subtitle
        case .sensitivities, .field: Typography.bodyStrong
        case .note: Typography.body
        }
    }
}

#Preview {
    ImportantNoteCard(important: ImportantToKnow(
        allergies: ["Fragrance"], sensitivities: ["Acids over 20%"],
        note: "Sensitive skin, prefers fragrance-free products"
    ))
    .padding()
}
