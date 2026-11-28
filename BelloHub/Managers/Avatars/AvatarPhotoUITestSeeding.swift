//
//  AvatarPhotoUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiAvatarPhoto`: her profile gets a landscape photo, so a UI test reaches Adjust framing (PHOTO-2) without the
/// photo library. Runs after the `onboarded` seed has made her profile; read straight from the launch arguments so
/// the shared `LaunchOptions` stays as it is for a one-test hook. DEBUG only.
enum AvatarPhotoUITestSeeding {
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies) async {
        guard ProcessInfo.processInfo.arguments.contains("-uiAvatarPhoto"),
              let profileID = try? await dependencies.vault.repository?.profile()?.id else { return }
        try? await dependencies.avatarPhotos.setPhoto(photo(), for: profileID)
    }

    /// 1600 x 1000 px: a light background, a dark disc left of the centre and a stripe on the right, so a change of
    /// framing is plain in a screenshot.
    private static func photo() -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 1600, height: 1000)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.9) { context in
            UIColor(red: 0.98, green: 0.85, blue: 0.75, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.45, green: 0.2, blue: 0.1, alpha: 1).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 420, y: 200, width: 600, height: 600))
            UIColor(red: 0.2, green: 0.45, blue: 0.3, alpha: 1).setFill()
            context.fill(CGRect(x: 1350, y: 0, width: 120, height: 1000))
        }
    }
}
#endif
