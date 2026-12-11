//
//  HealthFormNextStepCard.swift
//  BelloHub
//

import SwiftUI

/// A30 (D237): the next step for a new client, after she accepted the client's first booking request or saved the
/// client in the app: send the health form, so the answers are in before the visit. A suggestion, never a block:
/// "Later" puts it away. The same card in both places; the send goes through the message sheet's health form
/// (`ClientMessageRequest.Kind.healthForm`), as from the visit.
struct HealthFormNextStepCard: View {
    let firstName: String
    /// "bookingRequest" or "clientProfile": the identifiers' prefix.
    let identifierPrefix: String
    /// Send is the screen's one primary action where nothing else holds it (the accepted request, #17); on the record
    /// "Schedule" holds it, so Send stays secondary there.
    var isPrimary = false
    let onSend: () -> Void
    let onLater: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("healthFormNext.title")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                Text(LocalizedStringResource(
                    "healthFormNext.text",
                    defaultValue: "Send the health form so \(BidiIsolate.wrap(firstName)) can answer before the visit."
                ).localized(in: locale))
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            FittingRow(fillsWidth: true) {
                Button(action: onSend) {
                    Label { Text("appointment.sendHealthForm") } icon: { Image(icon: .document) }
                }
                .buttonStyle(isPrimary ? .belloPrimary : .belloSecondary)
                .accessibilityIdentifier("\(identifierPrefix).healthFormNext.send")
                Button(action: onLater) { Text("healthFormNext.later") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("\(identifierPrefix).healthFormNext.later")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
        // A container, so its id does not replace the Send and Later ids inside it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(identifierPrefix).healthFormNext")
    }
}
