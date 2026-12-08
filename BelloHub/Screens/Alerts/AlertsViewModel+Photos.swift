//
//  AlertsViewModel+Photos.swift
//  BelloHub
//

import Foundation

/// D206: a photo a client sent that waits in Alerts. "Use" puts it in place of hers, "Yes, it's {client}" says a photo
/// that only looked like hers is hers (it becomes her photo, or waits as "Use the new photo?"), "Not now" lets it go.
extension AlertsViewModel {
    func photo(_ action: MailboxAlertAction) {
        switch action {
        case .usePhoto(let id): Task { await usePhotoAsync(itemID: id) }
        case .confirmPhoto(let id): Task { await mailbox?.confirmPhotoOffer(id: id) }
        case .dismissPhoto(let id): mailbox?.dismissPhotoOffer(id: id)
        default: break
        }
    }

    /// Said the way her record says it (`ClientProfileView+Cover`); the row leaves, so a toast says it worked.
    func usePhotoAsync(itemID: String) async {
        guard let mailbox else { return }
        if let failure = await mailbox.usePhotoOffer(id: itemID) {
            toasts?.show(failure.message, kind: .problem)
        } else {
            let saved = LocalizedStringResource("toast.avatarPhoto.saved", defaultValue: "Photo saved")
            toasts?.show(String(interface: saved))
        }
    }
}
