//
//  MailboxService+FormItems.swift
//  BelloHub
//

import Foundation
import UniformTypeIdentifiers

/// The photos and files a client sent with one of her forms (D188 C5), one sealed envelope each. Each lands where it
/// belongs, marked "from the client": a photo in the client's photos, with the purpose the request gave (in the visit
/// the link was sent for when that visit has its record; otherwise in "Photos without a visit", which she organizes),
/// and a file in Documents → To see. The link names the client, only on this iPhone (SEC-03: the link inside the
/// envelope must be the one the server bound the item to). Nothing rings: the answer that follows them does, with its
/// generic text. Filing is idempotent by item (`MailboxItemUUID`), so a lost acknowledgement never keeps one twice.
extension MailboxService {
    /// The D188 kinds: a photo, a file, or a consent signed by link (F6, `MailboxService+Consents`).
    func processRequestItem(_ plaintext: Data, kind: MailboxKind, item: MailboxItem) async {
        switch kind {
        case .formPhoto: await processFormItem(plaintext, item: item, isPhoto: true)
        case .formFile: await processFormItem(plaintext, item: item, isPhoto: false)
        case .consentSignature: await processConsentSignature(plaintext, item: item)
        default: return
        }
    }

    func processFormItem(_ plaintext: Data, item: MailboxItem, isPhoto: Bool) async {
        let payload: FormItemPayload
        do {
            payload = try FormItemPayload.decode(plaintext, isPhoto: isPhoto)
        } catch {
            return record(item, .badPayload)
        }
        guard let repository = vault.repository else { return }
        guard let link = await link(for: item, payloadLinkID: payload.linkID.uuidString), !link.target.isHealth else {
            return record(item, .unmatched)
        }
        let id = MailboxItemUUID.make(itemID: item.id)
        let sentAt = payload.submittedAt ?? item.createdAt
        do {
            if isPhoto {
                let recordID = try await link.visit?.recordID(among: repository.records(for: link.clientID))
                try await fileClientPhoto(
                    payload, id: id, clientID: link.clientID, recordID: recordID, sentAt: sentAt, in: repository
                )
            } else {
                try await fileClientFile(payload, id: id, clientID: link.clientID, sentAt: sentAt, in: repository)
            }
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            formLinkAnswered?()
        } catch is PhotoProcessingError {
            // A picture that cannot be read is never worth asking the client again: it leaves quietly (D177).
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
        } catch {
            report(error)
        }
    }

    /// Through the same pipeline as a photo she takes (no more than 2048 px, re-encoded, no metadata), sealed.
    private func fileClientPhoto(
        _ payload: FormItemPayload, id: UUID, clientID: UUID, recordID: UUID?, sentAt: Date,
        in repository: any ClientRecordRepository
    ) async throws {
        guard try await !repository.photos(for: clientID).contains(where: { $0.id == id }) else { return }
        let data = try await formItemPhotos.process(payload.data)
        let photo = Photo(
            id: id, clientID: clientID, recordID: recordID, takenAt: sentAt, kind: payload.purpose ?? .before,
            visibility: .professionalOnly, captureSettings: nil, fromClient: true
        )
        try await repository.save(photo, data: data)
    }

    /// Kept as it came (a PDF), or through the photo pipeline when it is a picture, so it gets a thumbnail.
    private func fileClientFile(
        _ payload: FormItemPayload, id: UUID, clientID: UUID, sentAt: Date, in repository: any ClientRecordRepository
    ) async throws {
        let type = UTType(mimeType: payload.contentType) ?? .data
        let document: ConsentDocument
        if type.conforms(to: .image) {
            let prepared = try await formItemPhotos.process(payload.data)
            document = ConsentDocument(
                kind: .photo, fileName: payload.fileName, contentType: UTType.jpeg.identifier, data: prepared.image,
                thumbnail: prepared.thumbnail
            )
        } else {
            document = ConsentDocument(
                kind: .file, fileName: payload.fileName, contentType: type.identifier, data: payload.data,
                thumbnail: nil
            )
        }
        try await repository.importClientFile(ClientFile(
            id: id, clientID: clientID, createdAt: sentAt, fromClient: true, document: document
        ))
    }
}
