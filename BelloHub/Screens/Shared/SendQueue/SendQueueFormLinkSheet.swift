//
//  SendQueueFormLinkSheet.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// P8 (D248, F14): a "Follow-up photos" row of the send queue opens the send sheet on her photo form for that
    /// client; it opens the client's chat with the link ready and closes (D220). The chat it opens counts as the row
    /// sent (`SendQueueKind.templates`).
    func sendQueueFormLink(_ item: Binding<SendQueueItem?>) -> some View {
        belloSheet(item: item) { item in
            FormSendSheet(clientID: item.client.id, formID: item.photoFormID)
        }
    }
}
