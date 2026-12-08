//
//  MailboxAlertAction.swift
//  BelloHub
//

import Foundation

/// What a "From your clients" row asks the Alerts tab to do: the sheets it presents (a reaction note, a check visit,
/// a message, her export, the client picker) and the mailbox actions. Opening her record or her health section is a
/// `NavigationLink` on the row itself.
enum MailboxAlertAction: Equatable, Sendable {
    /// Mark a message handled, or dismiss an item that did not open or match: it leaves the list and the server.
    case resolve(MailboxAlerts.Item)
    /// One imported health form was opened or set aside.
    case importSeen(id: String)
    /// 4.9 Incident for the client, tied to the visit the check-in is about and started from what the client sent.
    case logReaction(clientID: UUID, appointmentID: UUID?, checkinID: String)
    /// Keep a check-in in the client's record (the note and the photo), then mark it handled (FT-10).
    case keepCheckin(MailboxAlerts.Item)
    /// 3.1 NewAppointment as a check after a reaction, for the service of that visit.
    case bookCheckVisit(clientID: UUID, serviceID: UUID?)
    /// A message to the client, ready to read and send.
    case message(clientID: UUID)
    /// 4.10 ExportRecord, for a copy request (or before a deletion).
    case exportData(clientID: UUID)
    /// Nothing named the client: she picks her. A health form is then put into that record.
    case chooseClient(itemID: String, isForm: Bool)
    /// D82: she confirms the client the item looked like; a health form is then put into that record.
    case confirmClient(itemID: String, clientID: UUID, isForm: Bool)
    /// D206: a client's photo. "Use" puts it in place of hers; "It's {client}" says the photo is that client's; "Not
    /// now" lets it go (it leaves the server).
    case usePhoto(itemID: String)
    case confirmPhoto(itemID: String)
    case dismissPhoto(itemID: String)
}
