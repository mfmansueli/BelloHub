//
//  ConsentRecord.swift
//  BelloHub
//

import Foundation

/// A client's consent, for her control. Two sources (D188): **paper** (D55), her own note that a client signed (or has
/// not yet signed) a paper handled in person, with, if she wants, a photo or a file of the signed sheet; and **link**,
/// the client read her consent text on her phone, agreed, wrote her full name (a guardian's for a minor) and drew her
/// signature (D191), sealed back to the app. The app writes no consent text either way: the text and its validity are
/// hers. A link record keeps the version and the hash of exactly what was signed (D228). Names, label, note, document,
/// signature, initials and the image-use answer are encrypted at rest.
///
/// The vault kind stays `consent`, so a record written before D55 (which carried a text version, a language and a
/// typed signature) is still read: it was signed, on its date, and the fields that no longer exist are ignored.
struct ConsentRecord: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    /// The category: treatment, photos, guardian or something of her own. It unlocks nothing (D143m).
    var kind: ConsentKind
    var isSigned: Bool
    /// When it was signed. Nil while it is not signed, or when she did not note the day.
    var signedAt: Date?
    var createdAt: Date
    /// The visit the paper belongs to, when she tied it to one. Optional: most documents are about the client, not one
    /// visit. Tying a document to a visit changes nothing about who can see the record.
    var recordID: UUID?
    /// Paper or link. Every record from before D188 reads as paper.
    var source: ConsentSource
    /// Link only: the consent form (`CustomForm.formID` of kind consent), and the version and hash of its text that
    /// the client saw and signed (`ConsentTextHash`).
    var consentFormID: UUID?
    var textVersion: Int?
    var textHash: String?

    // Encrypted at rest.
    /// Her own words ("Microblading consent, paper form"). Empty or nil shows the kind's title.
    var label: String?
    var note: String?
    var document: ConsentDocument?
    /// Link only: the full name the client (or, for a minor, the guardian) typed.
    var signedName: String?
    /// Link only: who signed for a client under 18, and how they are related to her.
    var guardian: ConsentGuardian?
    /// Link only: the drawn signature and the optional selfie (D191).
    var signature: ConsentSignature?
    /// Link only (D227): the pages of her document the client initialled, and when.
    var initials: [ConsentInitial]?
    /// Link only (D227): the client's answer to her image-use tick; nil when the consent did not ask.
    var allowsImageUse: Bool?
    /// When she first opened the signed copy of a consent signed away from her (by link, D231): until then it shows
    /// "To review" and waits in Alerts' "Answers to review" (`ConsentReviewRules`). Nil for one she never opened, and
    /// for one signed in front of her, which needs no look. Kept in the clear, like an answer's `reviewedAt`.
    var seenAt: Date?

    init(
        id: UUID,
        clientID: UUID,
        kind: ConsentKind,
        isSigned: Bool,
        signedAt: Date?,
        createdAt: Date,
        recordID: UUID? = nil,
        label: String? = nil,
        note: String? = nil,
        document: ConsentDocument? = nil,
        source: ConsentSource = .paper,
        consentFormID: UUID? = nil,
        textVersion: Int? = nil,
        textHash: String? = nil,
        signedName: String? = nil,
        guardian: ConsentGuardian? = nil,
        signature: ConsentSignature? = nil,
        initials: [ConsentInitial]? = nil,
        allowsImageUse: Bool? = nil,
        seenAt: Date? = nil
    ) {
        self.id = id
        self.clientID = clientID
        self.kind = kind
        self.isSigned = isSigned
        self.signedAt = signedAt
        self.createdAt = createdAt
        self.recordID = recordID
        self.label = label
        self.note = note
        self.document = document
        self.source = source
        self.consentFormID = consentFormID
        self.textVersion = textVersion
        self.textHash = textHash
        self.signedName = signedName
        self.guardian = guardian
        self.signature = signature
        self.initials = initials
        self.allowsImageUse = allowsImageUse
        self.seenAt = seenAt
    }

    private enum CodingKeys: String, CodingKey {
        case id, clientID, kind, isSigned, signedAt, createdAt, recordID, label, note, document
        case source, consentFormID, textVersion, textHash, signedName, guardian, signature, initials, allowsImageUse
        case seenAt
    }

    /// Reads the D188 shape, the D55 shape (no source: paper) and the shape before it. A record from before D55 has a
    /// `signedAt` and no `isSigned`: it was signed when it was written. Its `createdAt` is that date.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        clientID = try container.decode(UUID.self, forKey: .clientID)
        kind = try container.decodeIfPresent(ConsentKind.self, forKey: .kind) ?? ConsentKind.fallback
        let signed = try container.decodeIfPresent(Date.self, forKey: .signedAt)
        signedAt = signed
        isSigned = try container.decodeIfPresent(Bool.self, forKey: .isSigned) ?? (signed != nil)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? signed ?? .distantPast
        recordID = try container.decodeIfPresent(UUID.self, forKey: .recordID)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        note = try container.decodeIfPresent(String.self, forKey: .note)
        document = try container.decodeIfPresent(ConsentDocument.self, forKey: .document)
        source = try container.decodeIfPresent(ConsentSource.self, forKey: .source) ?? .paper
        consentFormID = try container.decodeIfPresent(UUID.self, forKey: .consentFormID)
        // A record from before D55 carried a text version as words ("2026-10"): it is not a version of hers, so nil.
        textVersion = (try? container.decodeIfPresent(Int.self, forKey: .textVersion)) ?? nil
        textHash = try container.decodeIfPresent(String.self, forKey: .textHash)
        signedName = try container.decodeIfPresent(String.self, forKey: .signedName)
        guardian = try container.decodeIfPresent(ConsentGuardian.self, forKey: .guardian)
        signature = try container.decodeIfPresent(ConsentSignature.self, forKey: .signature)
        initials = try container.decodeIfPresent([ConsentInitial].self, forKey: .initials)
        allowsImageUse = try container.decodeIfPresent(Bool.self, forKey: .allowsImageUse)
        seenAt = try container.decodeIfPresent(Date.self, forKey: .seenAt)
    }

    /// The moment the record stands for: the day it was signed, or the day she made the note.
    var effectiveDate: Date { signedAt ?? createdAt }
}
