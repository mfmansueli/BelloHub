//
//  ContactPickerHost.swift
//  BelloHub
//

import Contacts
import ContactsUI
import OSLog
import SwiftUI

/// The system's contact picker for SwiftUI (UIKit only through a representable, CLAUDE.md section 1). With a delegate
/// that implements the plural `didSelect`, the picker lets her tick several contacts and answers once. It runs
/// outside the app, so the app never sees a contact she did not tick.
///
/// Why a host and not `.sheet { picker }`: `CNContactPickerViewController` dismisses itself when she taps Done or
/// Cancel. Wrapped as the content of a SwiftUI sheet it was not the presented controller, so its dismissal went to the
/// controller under it and closed the whole import sheet: she chose her contacts, tapped Done and landed back where
/// she started with nothing imported (owner's bug, 2026-11-26). Here an empty controller sits behind the import and
/// presents the picker the UIKit way, so the picker's own dismissal closes only the picker.
struct ContactPickerHost: UIViewControllerRepresentable {
    /// Whether the picker should be on screen (`ContactsImporting.isPickerPresented`).
    let isRequested: Bool
    /// The contacts she chose as plain candidates, or nil when she cancelled.
    let onFinish: ([ImportCandidate]?) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let host = UIViewController()
        host.view.isUserInteractionEnabled = false
        host.view.accessibilityElementsHidden = true
        return host
    }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        let coordinator = context.coordinator
        coordinator.onFinish = onFinish
        switch ContactPickerPresentation.action(isRequested: isRequested, isShowing: coordinator.picker != nil) {
        case .present: coordinator.present(from: host)
        case .dismiss: coordinator.dismiss()
        case .none: break
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish)
    }

    /// The picker's delegate. Every way the picker can close (Done, Cancel, swiped away) answers exactly once.
    @MainActor
    final class Coordinator: NSObject, @preconcurrency CNContactPickerDelegate,
        @preconcurrency UIAdaptivePresentationControllerDelegate {
        fileprivate var onFinish: ([ImportCandidate]?) -> Void
        fileprivate private(set) var picker: CNContactPickerViewController?
        private let logger = Logger(subsystem: "app.bellohub", category: "import")

        init(onFinish: @escaping ([ImportCandidate]?) -> Void) {
            self.onFinish = onFinish
        }

        fileprivate func present(from host: UIViewController) {
            let picker = CNContactPickerViewController()
            picker.delegate = self
            picker.presentationController?.delegate = self
            self.picker = picker
            host.present(picker, animated: true)
            logger.info("Contact picker shown")
        }

        fileprivate func dismiss() {
            picker?.dismiss(animated: true)
            picker = nil
        }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contacts: [CNContact]) {
            logger.info("Contact picker returned \(contacts.count, privacy: .public) contacts")
            finish(ContactCandidateMapper.candidates(from: contacts))
        }

        func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
            logger.info("Contact picker cancelled")
            finish(nil)
        }

        func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
            logger.info("Contact picker swiped away")
            finish(nil)
        }

        /// The picker dismisses itself after Done and Cancel; only the first answer counts.
        private func finish(_ candidates: [ImportCandidate]?) {
            guard picker != nil else { return }
            picker = nil
            onFinish(candidates)
        }
    }
}
