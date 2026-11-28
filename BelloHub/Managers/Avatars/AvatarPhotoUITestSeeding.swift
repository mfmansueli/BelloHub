//
//  AvatarPhotoUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiAvatarPhoto`: her profile, and the seeded client Ana Costa when `-uiSeed clientWithHealth` made her, get a
/// landscape photo framed as a new one would be (the centre square saved, the whole photo kept beside it), so a UI test
/// reaches Adjust framing (PHOTO-2) without the photo library. Runs after the seeds have made the profile and the
/// client; read straight from the launch arguments so the shared `LaunchOptions` stays as it is for a one-test hook.
/// DEBUG only.
enum AvatarPhotoUITestSeeding {
    private static let size = CGSize(width: 1600, height: 1000)

    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies) async {
        guard ProcessInfo.processInfo.arguments.contains("-uiAvatarPhoto"),
              let repository = dependencies.vault.repository else { return }
        var owners: [UUID] = []
        if let profileID = try? await repository.profile()?.id { owners.append(profileID) }
        if (try? await repository.client(id: UITestSeeding.healthClientID)) != nil {
            owners.append(UITestSeeding.healthClientID)
        }
        // The centre square, as the step frames a new photo before she moves it.
        let side = min(size.width, size.height)
        let crop = CGRect(
            x: (size.width - side) / 2 / size.width, y: 0, width: side / size.width, height: side / size.height
        )
        let original = AvatarOriginalChange.replace(AvatarPhotoOriginal(image: photo(), crop: crop))
        for owner in owners {
            try? await dependencies.avatarPhotos.setPhoto(square(side: side), for: owner, original: original)
        }
    }

    /// 1600 x 1000 px: a light background, a dark disc left of the centre and a stripe on the right, so a change of
    /// framing is plain in a screenshot.
    private static func photo() -> Data {
        render(CGSize(width: size.width, height: size.height), shift: 0)
    }

    private static func square(side: CGFloat) -> Data {
        render(CGSize(width: side, height: side), shift: (size.width - side) / 2)
    }

    private static func render(_ canvas: CGSize, shift: CGFloat) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: canvas, format: format).jpegData(withCompressionQuality: 0.9) { context in
            context.cgContext.translateBy(x: -shift, y: 0)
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
