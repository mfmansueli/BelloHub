//
//  VaultKeyDiagnostics.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// Debug builds only: the last key check's verdict in the app's Caches folder (`vault-key-check.json`), so a
/// read-only copy of the app's container shows whether her iPhones hold the same key and serve the same form key
/// (D201). Fingerprints and key ids only: hashes and public-key ids, never a key.
enum VaultKeyDiagnostics {
    private struct Entry: Encodable {
        let at: Date
        let opens: Bool
        let fingerprint: String?
        let accepted: String?
        let inboxKeyID: String?
    }

    static func write(opens: Bool, fingerprint: String?, accepted: String?, inboxKeyID: String?) {
        guard !LaunchOptions.current.isUITesting,
              let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        let entry = Entry(
            at: Date(), opens: opens, fingerprint: fingerprint, accepted: accepted, inboxKeyID: inboxKeyID
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(entry) else { return }
        try? data.write(to: folder.appending(path: "vault-key-check.json"), options: .atomic)
    }
}
#endif
