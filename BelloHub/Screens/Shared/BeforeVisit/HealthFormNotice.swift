//
//  HealthFormNotice.swift
//  BelloHub
//

import SwiftUI

/// A30 (D237, CV-TP2): the next step for a new client, after she saved the client or accepted the client's first
/// booking request: send the health form, so the answers are in before the visit. A notice, never a block: "Later"
/// puts it away. "Send" opens the one Send sheet with the health form ticked (I12, CV-PE1), the same sheet as Before
/// you start and Documents. On the record it counts as one of the two notices under the cover (decision 10).
struct HealthFormNotice: View {
    let clientID: UUID
    let firstName: String
    /// "bookingRequest" or "clientProfile": the identifiers' prefix.
    let identifierPrefix: String
    /// Called once she sent it or chose Later: the notice leaves.
    let onDone: () -> Void

    @State private var sends = false
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    private var tileLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
    }

    var body: some View {
        // At the accessibility sizes the tile goes over the words, so "Anamnesebogen" keeps the whole width.
        tileLayout {
            IconTile(icon: .clipboard, area: .forms)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("clientRecord.documents.healthForm")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                Text(LocalizedStringResource(
                    "healthFormNext.text",
                    defaultValue: "Send the health form so \(BidiIsolate.wrap(firstName)) can answer before the visit."
                ).localized(in: locale))
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                FittingRow(spacing: Spacing.md) {
                    Button { sends = true } label: { Text("beforeVisit.send") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("\(identifierPrefix).healthFormNext.send")
                    Button(action: onDone) { Text("healthFormNext.later") }
                        .buttonStyle(.belloQuietLink)
                        .accessibilityIdentifier("\(identifierPrefix).healthFormNext.later")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        // A container, so its id does not replace the Send and Later ids inside it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(identifierPrefix).healthFormNext")
        .belloSheet(isPresented: $sends, onDismiss: onDone) {
            FormSendSheet(clientID: clientID, healthChosen: true) { _, _, _ in EmptyView() }
        }
    }
}
