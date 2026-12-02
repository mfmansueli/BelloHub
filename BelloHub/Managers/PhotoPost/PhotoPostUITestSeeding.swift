//
//  PhotoPostUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiPostPhotos 2`: that many drawn photos of the seeded client, one visit each, oldest first, for the post editor's
/// UI tests (`-uiRoute photoPost`). `-uiPostProcedure` is the name on the post. DEBUG only.
enum PhotoPostUITestSeeding {
    static var procedure: String {
        LaunchOptions.current.uiPostProcedure ?? "Deep cleansing facial"
    }

    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        guard let count = options.uiPostPhotos, let repository = dependencies.vault.repository else { return }
        let now = Date()
        for index in 0..<count {
            let kind: PhotoKind = index == 0 ? .before : index == count - 1 ? .after : .progress
            let photo = Photo(
                id: UUID(), clientID: UITestSeeding.healthClientID, recordID: UUID(),
                takenAt: now.addingTimeInterval(Double(index - count) * 86_400), kind: kind,
                visibility: .professionalOnly
            )
            let image = picture(number: index, of: count)
            try? await repository.save(photo, data: PhotoData(image: image, thumbnail: image))
        }
    }

    /// A drawn face whose blush fades from one photo to the next, so "before" and "after" differ in a screenshot.
    private static func picture(number: Int, of count: Int) -> Data {
        let size = CGSize(width: 1200, height: 1600)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let redness = 1 - CGFloat(number) / CGFloat(max(count - 1, 1))
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.9) { context in
            func fill(_ rect: CGRect, _ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) {
                UIColor(red: red, green: green, blue: blue, alpha: alpha).setFill()
                context.cgContext.fillEllipse(in: rect)
            }
            UIColor(red: 0.72, green: 0.78, blue: 0.8, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            fill(CGRect(x: 230, y: 180, width: 740, height: 1000), 0.22, 0.14, 0.1)
            fill(CGRect(x: 310, y: 340, width: 580, height: 800), 0.89, 0.72, 0.62)
            fill(CGRect(x: 420, y: 630, width: 110, height: 60), 0.15, 0.1, 0.08)
            fill(CGRect(x: 670, y: 630, width: 110, height: 60), 0.15, 0.1, 0.08)
            fill(CGRect(x: 520, y: 950, width: 160, height: 50), 0.7, 0.35, 0.33)
            fill(CGRect(x: 380, y: 780, width: 130, height: 110), 0.8, 0.2, 0.2, 0.6 * redness)
            fill(CGRect(x: 690, y: 780, width: 130, height: 110), 0.8, 0.2, 0.2, 0.6 * redness)
        }
    }
}
#endif
