//
//  RecordPhotosUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation
import UIKit

/// What `-uiRecordPhotos` adds on top of `-uiRecords`: photos of Ana Costa, drawn here (no real person). The visit
/// locked two days ago has a before, an after and a progress photo; the open visit has one before; a plan of six peels
/// has four recorded sessions, each with a photo. The ids are fixed so a test can address them. DEBUG only.
enum RecordPhotosUITestSeeding {
    static let argument = "-uiRecordPhotos"
    static let lockedBeforeID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B001") ?? UUID()
    static let lockedAfterID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B002") ?? UUID()
    static let lockedProgressID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B003") ?? UUID()
    static let openBeforeID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B004") ?? UUID()
    static let newestSessionID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B104") ?? UUID()

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let now = Date()
        let clientID = UITestSeeding.healthClientID
        func save(_ id: UUID, record: UUID, at date: Date, kind: PhotoKind, redness: CGFloat) async {
            let photo = Photo(
                id: id, clientID: clientID, recordID: record, takenAt: date, kind: kind, visibility: .professionalOnly
            )
            try? await repository.save(photo, data: picture(redness: redness))
        }
        let locked = now.addingTimeInterval(-2 * 86_400)
        let visit = RecordUITestSeeding.lockedRecordID
        await save(lockedBeforeID, record: visit, at: locked, kind: .before, redness: 0.5)
        await save(lockedAfterID, record: visit, at: locked.addingTimeInterval(3_600), kind: .after, redness: 0)
        await save(lockedProgressID, record: visit, at: locked.addingTimeInterval(1_800), kind: .progress, redness: 0.2)
        await save(openBeforeID, record: RecordUITestSeeding.openRecordID, at: now.addingTimeInterval(-3_600),
                   kind: .before, redness: 0.4)

        let plan = SessionPlan(
            clientID: clientID, name: "", serviceName: "Chemical peel", totalSessions: 6, intervalWeeks: 3,
            startDate: now.addingTimeInterval(-90 * 86_400), remindToRebook: false
        )
        try? await repository.save(plan)
        let kinds: [PhotoKind] = [.before, .progress, .progress, .after]
        for (index, kind) in kinds.enumerated() {
            let date = now.addingTimeInterval(-Double(86 - index * 21) * 86_400)
            let recordID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B10\(index + 1)") ?? UUID()
            try? await repository.save(TreatmentRecord(
                id: recordID, clientID: clientID, serviceName: "Chemical peel", createdAt: date, performedAt: date,
                result: .good, sessionPlanID: plan.id
            ))
            await save(UUID(), record: recordID, at: date, kind: kind, redness: 0.5 - CGFloat(index) * 0.16)
        }
    }

    /// A drawn face; `redness` 0 to 0.5 tints its cheeks, so a before and an after differ at a glance.
    private static func picture(redness: CGFloat) -> PhotoData {
        PhotoData(
            image: render(CGSize(width: 900, height: 1_200), redness: redness).jpegData(compressionQuality: 0.8)
                ?? Data(),
            thumbnail: render(CGSize(width: 240, height: 320), redness: redness).jpegData(compressionQuality: 0.7)
                ?? Data()
        )
    }

    private static func render(_ size: CGSize, redness: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            func ellipse(_ midX: CGFloat, _ midY: CGFloat, _ width: CGFloat, _ height: CGFloat, _ color: UIColor) {
                color.setFill()
                context.cgContext.fillEllipse(in: CGRect(
                    x: (midX - width / 2) * size.width, y: (midY - height / 2) * size.height,
                    width: width * size.width, height: height * size.height
                ))
            }
            UIColor(red: 0.36, green: 0.3, blue: 0.26, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            ellipse(0.5, 0.42, 0.62, 0.62, UIColor(red: 0.18, green: 0.13, blue: 0.1, alpha: 1))
            ellipse(0.5, 1, 0.95, 0.5, UIColor(white: 0.9, alpha: 1))
            ellipse(0.5, 0.45, 0.46, 0.46, UIColor(red: 0.9, green: 0.72, blue: 0.59, alpha: 1))
            for side in [0.4, 0.6] {
                ellipse(side, 0.5, 0.12, 0.08, UIColor(red: 0.77, green: 0.2, blue: 0.2, alpha: redness))
                ellipse(side, 0.42, 0.06, 0.02, UIColor(white: 0.15, alpha: 1))
            }
        }
    }
}
#endif
