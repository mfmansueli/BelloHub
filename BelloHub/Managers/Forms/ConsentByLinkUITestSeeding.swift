//
//  ConsentByLinkUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation
import UIKit

/// What `-uiConsentByLink` adds to the vault for `ConsentByLinkUITests` (D188 G, F6): one of her consents by link,
/// already sent once, and the client Ana Costa's signature of it, filed as the mailbox files one (source link, the
/// version and hash of the words she saw, her name and her drawing), with the answered link it came through, so the
/// consent's Versions page lists her (A24b, D228). Run it with `-uiSeed clientWithHealth`. Kept apart
/// from `-uiDocuments`, whose Kept counts other tests read. Fictional data. DEBUG only.
enum ConsentByLinkUITestSeeding {
    static let argument = "-uiConsentByLink"
    static let consentFormID = id(1)
    static let signedConsentID = id(2)
    static let title = "Chemical peel consent"

    private static func id(_ last: Int) -> UUID {
        UUID(uuidString: String(format: "C0FFEE00-0000-4000-8000-0000000C%04d", last)) ?? UUID()
    }

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let now = Date()
        let signedAt = now.addingTimeInterval(-2 * 86_400)
        let words = FormConsentText(text: """
        I understand how a chemical peel works, what it can cause and how to look after my skin afterwards.
        I agree to have it done.
        """)
        try? await repository.save(CustomForm(
            formID: consentFormID, title: title, createdAt: now.addingTimeInterval(-30 * 86_400), usedAt: signedAt,
            kind: .consent, consent: words
        ))
        try? await repository.save(ConsentRecord(
            id: signedConsentID, clientID: UITestSeeding.healthClientID, kind: .treatment, isSigned: true,
            signedAt: signedAt, createdAt: signedAt, label: title, source: .link, consentFormID: consentFormID,
            textVersion: 1, textHash: words.hash, signedName: "Ana Costa", guardian: nil,
            signature: ConsentSignature(drawing: drawing(), selfie: nil)
        ))
        try? await repository.save(FormLink(
            id: signedConsentID, clientID: UITestSeeding.healthClientID,
            target: .custom(formID: consentFormID, version: 1), title: title, questionCount: 0,
            createdAt: signedAt.addingTimeInterval(-3_600), expiresAt: signedAt.addingTimeInterval(29 * 86_400),
            answeredAt: signedAt, formKind: .consent
        ))
    }

    /// A short stroke, as the page sends a signature: a PNG.
    private static func drawing() -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 240, height: 80), format: format).pngData { context in
            UIColor.black.setStroke()
            context.cgContext.setLineWidth(3)
            context.cgContext.move(to: CGPoint(x: 20, y: 60))
            context.cgContext.addCurve(
                to: CGPoint(x: 220, y: 30), control1: CGPoint(x: 80, y: 0), control2: CGPoint(x: 140, y: 90)
            )
            context.cgContext.strokePath()
        }
    }
}
#endif
