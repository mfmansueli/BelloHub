//
//  View+AvatarPhotoPicker.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Carries out a photo menu's choice for `ownerID` (`AvatarPhotoPicker`): set `action` to present a picker or to
    /// remove the photo.
    func avatarPhotoPicker(
        ownerID: UUID?, prefersFrontCamera: Bool = false, action: Binding<AvatarPhotoAction?>
    ) -> some View {
        modifier(AvatarPhotoPicker(ownerID: ownerID, prefersFrontCamera: prefersFrontCamera, action: action))
    }
}
