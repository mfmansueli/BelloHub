//
//  RequestSummaryCard.swift
//  BelloHub
//

import SwiftUI

/// The client, the service and the time a request is about, and the note the client wrote (2.10, 2.11). The time part
/// is the caller's (one time for a booking, "now" and "asks for" for a reschedule). The header and the note are one
/// element each for VoiceOver.
struct RequestSummaryCard<Times: View>: View {
    let clientName: String
    /// Her client, when the phone or the visit tells who it is: the face and colors every other screen shows. Nil for
    /// someone new to her.
    let clientID: UUID?
    let serviceLine: String
    let note: String?
    /// The note's label: "Note" for a reschedule; "Written by the client" on a booking request (D319).
    var noteTitle: LocalizedStringKey = "inbox.note"
    /// A line under the note that says where it goes (a booking request before her answer); nil draws none.
    var noteFooter: Text?
    let identifier: String
    @ViewBuilder var times: Times
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(spacing: Spacing.row) {
                PhotoAvatar(name: clientName, ownerID: clientID, size: 52)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: clientName).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(spoken: serviceLine, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(identifier).client")
            times
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            if let note, !note.isEmpty {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(noteTitle).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    Text(verbatim: note)
                        .font(Typography.body).foregroundStyle(Palette.sageText)
                        .textSelection(.enabled)
                        .padding(Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                        )
                    if let noteFooter {
                        noteFooter.font(Typography.footnote).foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("\(identifier).note")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }
}
