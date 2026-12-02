//
//  PostShareSheet.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The system share sheet for the post's pictures. `ShareLink` cannot leave a destination out, and a client's photo never
/// goes to the camera roll (docs/06), so the sheet is wrapped here like `ActivityShareSheet`, which needs a file; these
/// pictures are never written to one.
struct PostShareSheet: UIViewControllerRepresentable {
    static let excluded: [UIActivity.ActivityType] = [.saveToCameraRoll]

    let items: [PostShareItem]
    let title: String
    let onFinish: () -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let configuration = UIActivityItemsConfiguration(itemProviders: items.map { $0.provider() })
        configuration.metadataProvider = { [title] key in key == .title ? title : nil }
        let controller = UIActivityViewController(activityItemsConfiguration: configuration)
        controller.excludedActivityTypes = Self.excluded
        controller.completionWithItemsHandler = { _, _, _, _ in
            Task { @MainActor in onFinish() }
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
