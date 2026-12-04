//
//  AppointmentPhotoLine.swift
//  BelloHub
//

import SwiftUI

/// "No photo yet · Take photo" on the appointment of a client with no photo (D177): when she arrives, the professional
/// takes one with the app's own camera and the same Move and scale step as on the record (`avatarPhotoPicker`, PHOTO-2;
/// the photo library where there is no camera). Never required. It leaves as soon as the client has a photo
/// (`AppointmentDetailRules.showsPhotoLine`).
struct AppointmentPhotoLine: View {
    let clientID: UUID

    @State private var action: AvatarPhotoAction?

    var body: some View {
        ListCard {
            LineWithAction(action: .button(
                Text("appointment.photo.take"), identifier: "appointment.photo.take", perform: take
            )) {
                Label {
                    Text("appointment.photo.none")
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(icon: .camera)
                        .iconFont(15, weight: .semibold)
                        .foregroundStyle(IconTile.Area.clients.icon)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.photo")
        // A client's photo: the back camera, as on her record.
        .avatarPhotoPicker(ownerID: clientID, action: $action)
    }

    private func take() {
        action = CameraPhotoPicker.isAvailable ? .camera : .library
    }
}

#if DEBUG
#Preview {
    AppointmentPhotoLine(clientID: UUID())
        .padding()
        .background(Palette.bg)
}
#endif
