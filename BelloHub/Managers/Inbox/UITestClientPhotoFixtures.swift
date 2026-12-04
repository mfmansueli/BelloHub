//
//  UITestClientPhotoFixtures.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiInbox clientPhoto` (D177): Helena sends two photos of herself after booking. The first becomes her photo (she
/// had none); the second, which arrives once she has one, waits on her record as "Use the new photo?". Drawn shapes,
/// no real face. DEBUG only.
enum UITestClientPhotoFixtures {
    static let firstItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000011"
    static let secondItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000012"

    static func items(now: Date) -> [UITestInboxFixtures.SealedFixture] {
        let warm = UIColor(red: 0.85, green: 0.62, blue: 0.55, alpha: 1)
        let cool = UIColor(red: 0.55, green: 0.7, blue: 0.85, alpha: 1)
        return [
            fixture(id: firstItemID, minutesAgo: 7, color: warm, now: now),
            fixture(id: secondItemID, minutesAgo: 3, color: cool, now: now)
        ]
    }

    private static func fixture(id: String, minutesAgo: Double, color: UIColor, now: Date)
        -> UITestInboxFixtures.SealedFixture {
        let payload: [String: Any] = [
            "schema": 1, "bookingId": UITestInboxFixtures.helenaBookingID,
            "photoJpeg": photo(color).base64EncodedString(),
            "submittedAt": CallableJSON.instant(now.addingTimeInterval(-minutesAgo * 60)), "_pad": ""
        ]
        return UITestInboxFixtures.SealedFixture(
            id: id, kind: .avatar, bookingID: UITestInboxFixtures.helenaBookingID, minutesAgo: minutesAgo,
            plaintext: (try? JSONSerialization.data(withJSONObject: payload)) ?? Data()
        )
    }

    /// 400 x 400 px, as the page sends it: a colored background and a darker disc.
    private static func photo(_ color: UIColor) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 400, height: 400)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.3, green: 0.2, blue: 0.18, alpha: 1).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 110, y: 80, width: 180, height: 220))
        }
    }
}
#endif
