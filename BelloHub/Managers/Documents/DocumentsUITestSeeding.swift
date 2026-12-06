//
//  DocumentsUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation
import UIKit

/// What `-uiDocuments` adds to the vault for Documents' UI tests (D188, F4): for the seeded client Ana Costa, four
/// signed papers, a patch test read and one seen later (Waiting), a file she keeps, and a file and a photo the client
/// sent through a form (To see, and History's "Sent photos and files"). Kept then holds six documents of three kinds,
/// so its filter shows. The ids are fixed so a test can address each row. Run it with `-uiSeed clientWithHealth`.
/// Fictional data. DEBUG only.
enum DocumentsUITestSeeding {
    static let argument = "-uiDocuments"
    static let waitingTestID = id(1)
    static let keptTestID = id(2)
    static let keptFileID = id(3)
    static let sentFileID = id(4)
    static let sentPhotoID = id(5)

    private static func id(_ last: Int) -> UUID {
        UUID(uuidString: String(format: "C0FFEE00-0000-4000-8000-0000000D%04d", last)) ?? UUID()
    }

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let client = UITestSeeding.healthClientID
        let now = Date()
        let day: TimeInterval = 86_400
        for (index, label) in ["Peeling consent", "Photo consent", "Laser consent", "Botox consent"].enumerated() {
            let at = now.addingTimeInterval(-Double(index + 10) * day)
            try? await repository.save(ConsentRecord(
                id: id(100 + index), clientID: client, kind: .treatment, isSigned: true, signedAt: at, createdAt: at,
                label: label
            ))
        }
        try? await repository.save(PatchTest(
            id: keptTestID, clientID: client, testedAt: now.addingTimeInterval(-20 * day), observedHours: 48,
            product: "Calming serum", area: nil, result: .noReaction, notes: nil
        ))
        try? await repository.save(PatchTest(
            id: waitingTestID, clientID: client, testedAt: now.addingTimeInterval(-3_600), observedHours: 48,
            product: "Brow tint", area: nil, result: nil, notes: nil
        ))
        let pdf = ConsentDocument(
            kind: .file, fileName: "blood-test.pdf", contentType: "com.adobe.pdf", data: Data("%PDF-1.4".utf8)
        )
        try? await repository.save(ClientFile(
            id: keptFileID, clientID: client, createdAt: now.addingTimeInterval(-5 * day), label: "Blood test",
            document: pdf
        ))
        _ = try? await repository.importClientFile(ClientFile(
            id: sentFileID, clientID: client, createdAt: now.addingTimeInterval(-600), fromClient: true,
            label: "Dermatologist report", document: pdf
        ))
        let photo = Photo(
            id: sentPhotoID, clientID: client, recordID: nil, takenAt: now.addingTimeInterval(-600), kind: .before,
            visibility: .professionalOnly, captureSettings: nil, fromClient: true
        )
        try? await repository.save(photo, data: image())
    }

    private static func image() -> PhotoData {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        func render(_ side: CGFloat) -> Data {
            UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
                UIColor.systemTeal.setFill()
                context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            }.jpegData(compressionQuality: 0.7) ?? Data()
        }
        return PhotoData(image: render(600), thumbnail: render(200))
    }
}
#endif
