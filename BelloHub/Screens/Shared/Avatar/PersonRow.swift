//
//  PersonRow.swift
//  BelloHub
//

import SwiftUI

/// One person in a list of people (D160): a 52 pt picture, the name, the lines under it, and only the words that need
/// her (a new answer, "Cancels often") or a tag as chips. The one row of the Clients list, the client picker, choices
/// of a client, form answers and links, follow-ups, merge, import, the waitlist, running late and the visits of a
/// closed time. Rows of visits with a time at the end (Home, the calendar) keep their own size.
///
/// The row brings its own room above and below: in a native list use `PersonRowMetrics.listInsets`, in a card
/// `ListCard(dividerInset: PersonRowMetrics.dividerInset)` and the card's side padding.
struct PersonRow<Details: View, Badges: View>: View {
    typealias Content = ListRowContent<PersonPicture, Details, Badges>

    let name: String
    let person: PersonPicture.Person
    var titleIsHeader = false
    var accessories: [Content.Accessory] = []
    var wordsIdentifier: String?
    @ViewBuilder var details: Details
    @ViewBuilder var badges: Badges

    @Environment(\.locale) private var locale

    var body: some View {
        Content(
            // A name may come isolated (an imported contact in Arabic): shown so, read without the marks.
            title: Text(spoken: name, locale: locale), titleIsHeader: titleIsHeader, accessories: accessories,
            isPerson: true, wordsIdentifier: wordsIdentifier
        ) {
            PersonPicture(name: name, person: person)
        } details: {
            details
        } badges: {
            badges
        }
    }
}

extension PersonRow where Badges == EmptyView {
    init(
        name: String, person: PersonPicture.Person, titleIsHeader: Bool = false, accessories: [Content.Accessory] = [],
        @ViewBuilder details: () -> Details
    ) {
        self.init(
            name: name, person: person, titleIsHeader: titleIsHeader, accessories: accessories, details: details,
            badges: { EmptyView() }
        )
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: PersonRowMetrics.dividerInset) {
        PersonRow(name: "Ana Costa", person: .unknown(id: "ana")) {
            Text("clients.badge.new")
        }
        .padding(.horizontal, Spacing.md)
        PersonRow(name: "Maria Aparecida dos Santos Oliveira", person: .unknown(id: "maria"), accessories: [.chevron]) {
            Text(verbatim: "4 Sep, Glow Facial")
        } badges: {
            StatusChip(label: "clients.badge.newAnswer", style: StatusPalette.pending)
        }
        .padding(.horizontal, Spacing.md)
    }
    .padding()
    .background(Palette.bg)
}
#endif
