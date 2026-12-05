//
//  MessageShareSheet.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The system share sheet for a message to one client, the "Another way" of `ClientSendControls` (D179). `ShareLink`
/// cannot say whether she shared or where, and a form link's status says "Shared on WhatsApp" only when she did (D132),
/// so the sheet is wrapped here (UIKit only through a representable). A link goes with its sentence, as one text
/// (`ClientLinkMessage`).
struct MessageShareSheet: UIViewControllerRepresentable {
    let text: String
    /// Called once when the sheet closes: how she shared, nil when she closed it without sharing.
    let onFinish: (_ sent: ClientSendChannel?) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        // A message to a client never belongs in a reading list or a contact card.
        controller.excludedActivityTypes = [.addToReadingList, .assignToContact, .saveToCameraRoll]
        controller.completionWithItemsHandler = { activity, completed, _, _ in
            let sent = completed ? Self.channel(for: activity) : nil
            Task { @MainActor in onFinish(sent) }
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}

    /// WhatsApp's share extension says its bundle id; Copy is the system's own; anything else is another app.
    static func channel(for activity: UIActivity.ActivityType?) -> ClientSendChannel {
        guard let activity else { return .otherApp }
        if activity == .copyToPasteboard { return .copied }
        return activity.rawValue.localizedCaseInsensitiveContains("whatsapp") ? .whatsApp : .otherApp
    }
}
