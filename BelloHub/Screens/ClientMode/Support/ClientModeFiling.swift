//
//  ClientModeFiling.swift
//  BelloHub
//

import Foundation

/// How what the client did in client mode becomes her record (P4, D240), with no IO: the same `ConsentRecord` and
/// `FormResponse` as by link, marked as done here. Nothing goes to a server: the vault keeps it, sealed, and her iCloud
/// copy syncs it like any record.
enum ClientModeFiling {
    /// What a form filed in person keeps besides the answer: each photo with its purpose and each file.
    struct FormFiling: Equatable, Sendable {
        let response: FormResponse
        let photos: [PhotoItem]
        let files: [ClientFile]
    }

    struct PhotoItem: Equatable, Sendable {
        let photo: Photo
        let data: PhotoData
    }

    /// Where an answer in person says it came from: no link and no mailbox item, so this marks it as its own.
    static func sourceItemID(for responseID: UUID) -> String { "inPerson.\(responseID.uuidString.lowercased())" }

    /// The signed consent, or nil while something is still missing (`ClientModeRules.missing`) or the form is not a
    /// consent with words. Kept with the version and the hash of exactly what was signed, the name, the drawing, the
    /// selfie, the initials and the image-use answer (D227, D228), signed now.
    static func consent(
        of form: CustomForm, clientID: UUID, state: ClientModeConsentState, id: UUID, now: Date
    ) -> ConsentRecord? {
        guard form.kind == .consent, let consent = form.consent, !consent.isEmpty,
              ClientModeRules.canSign(state, consent: consent), let drawing = state.drawing
        else { return nil }
        let name = state.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return ConsentRecord(
            id: id, clientID: clientID, kind: .treatment, isSigned: true, signedAt: now, createdAt: now,
            label: form.title, source: .inPerson, consentFormID: form.formID, textVersion: form.version,
            textHash: consent.hash, signedName: name,
            signature: ConsentSignature(drawing: drawing, selfie: consent.asksSelfie ? state.selfie : nil),
            initials: initials(state, consent: consent),
            allowsImageUse: consent.imageUse == nil ? nil : state.allowsImageUse
        )
    }

    /// The answer, its photos (in the client's photos, "From the client", with the purpose the request gave) and its
    /// files (Documents), all tied to one another like the ones a link brings. The answer waits in "To review": she has
    /// not read it yet, the client filled it in alone.
    static func form(
        _ form: CustomForm, clientID: UUID, answers: ClientModeAnswers, locale: Locale, now: Date,
        makeID: () -> UUID = { UUID() }
    ) -> FormFiling {
        let page = PublicForm(form)
        let responseID = makeID()
        let response = FormResponse(
            id: responseID, clientID: clientID, formID: form.formID, version: form.version,
            answers: answers.formAnswers(of: page, form: form, locale: locale), linkID: nil,
            sourceItemID: sourceItemID(for: responseID), localeID: locale.identifier, submittedAt: now,
            receivedAt: now
        )
        var photos: [PhotoItem] = []
        var files: [ClientFile] = []
        for question in page.questions {
            let taken = answers.photos[question.id] ?? [:]
            for place in taken.keys.sorted() {
                guard let data = taken[place] else { continue }
                photos.append(PhotoItem(
                    photo: Photo(
                        id: makeID(), clientID: clientID, recordID: nil, takenAt: now,
                        kind: question.photo?.purpose ?? .before, visibility: .professionalOnly,
                        captureSettings: nil, fromClient: true
                    ),
                    data: data
                ))
            }
            for document in answers.files[question.id] ?? [] {
                files.append(ClientFile(
                    id: makeID(), clientID: clientID, createdAt: now, fromClient: true, formResponseID: responseID,
                    document: document
                ))
            }
        }
        return FormFiling(response: response, photos: photos, files: files)
    }

    /// D227: the pages initialled that the document has; nil when the consent did not ask for initials.
    static func initials(_ state: ClientModeConsentState, consent: FormConsentText) -> [ConsentInitial]? {
        guard consent.asksInitials, let pages = consent.attachment?.pages.count else { return nil }
        return state.initialled.filter { $0.key < pages }.sorted { $0.key < $1.key }
            .map { ConsentInitial(page: $0.key, at: $0.value) }
    }
}
