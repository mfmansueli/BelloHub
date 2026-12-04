//
//  ConsentsCard.swift
//  BelloHub
//

import SwiftUI

/// One folder of papers signed in person: her health forms (D60) or her consents (D55), the most recent first. Add is
/// in the header, as in every list (D167); an empty folder is only its words (D170). Each row opens the record for
/// editing.
struct ConsentsCard: View {
    /// Which folder: the words and identifiers differ, the rows and the sheet are the same.
    enum Folder {
        case healthForms
        case consents

        fileprivate var title: LocalizedStringKey {
            self == .healthForms ? "health.section.forms" : "health.section.consent"
        }

        fileprivate var empty: LocalizedStringKey {
            self == .healthForms ? "health.forms.empty" : "health.consent.empty"
        }

        fileprivate var add: LocalizedStringKey {
            self == .healthForms ? "health.forms.add" : "health.consent.add"
        }

        fileprivate var footnote: LocalizedStringKey {
            self == .healthForms ? "health.forms.footnote" : "health.consent.footnote"
        }

        /// "health.forms" or "health.consent", the prefix of the identifiers.
        fileprivate var prefix: String {
            self == .healthForms ? "health.forms" : "health.consent"
        }

        fileprivate var addIdentifier: String {
            self == .healthForms ? "health.addFormButton" : "health.addConsentButton"
        }
    }

    var folder = Folder.consents
    let consents: [ConsentRecord]
    let formatters: Formatters
    let onOpen: (ConsentRecord) -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                title: Text(folder.title),
                trailing: .add(identifier: folder.addIdentifier, hint: Text(folder.add), perform: onAdd)
            )
            if consents.isEmpty {
                Text(folder.empty)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("\(folder.prefix).empty")
            } else {
                list
            }
            Text(folder.footnote)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .padding(.top, Spacing.sm)
                .accessibilityIdentifier("\(folder.prefix).footnote")
        }
    }

    private var list: some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(consents) { consent in
                ConsentRecordRow(
                    record: consent, formatters: formatters, identifier: "\(folder.prefix).\(consent.id.uuidString)"
                ) {
                    onOpen(consent)
                }
            }
        }
        .environment(\.isOnMist, false)
    }
}
