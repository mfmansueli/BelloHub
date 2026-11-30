//
//  FormLinkShareSheet.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The system share sheet for a form link. `ShareLink` cannot say whether she shared or where, and the link's status
/// says "Shared on WhatsApp" only when she did (D132), so the sheet is wrapped here (UIKit only through a
/// representable). Only the link goes: she writes her own words in the chat.
struct FormLinkShareSheet: UIViewControllerRepresentable {
    let url: URL
    /// Called once when the sheet closes: the channel she used, nil when she closed it without sharing.
    let onFinish: (_ channel: FormLinkChannel?) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        // A link to a client's form never belongs in a reading list or a contact card.
        controller.excludedActivityTypes = [.addToReadingList, .assignToContact, .saveToCameraRoll]
        controller.completionWithItemsHandler = { activity, completed, _, _ in
            let channel = completed ? Self.channel(for: activity) : nil
            Task { @MainActor in onFinish(channel) }
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}

    /// WhatsApp's share extension says its bundle id; Copy is the system's own; anything else is "shared".
    static func channel(for activity: UIActivity.ActivityType?) -> FormLinkChannel {
        guard let activity else { return .shareSheet }
        if activity == .copyToPasteboard { return .copy }
        return activity.rawValue.localizedCaseInsensitiveContains("whatsapp") ? .whatsApp : .shareSheet
    }
}
