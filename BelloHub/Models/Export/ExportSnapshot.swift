//
//  ExportSnapshot.swift
//  BelloHub
//

import Foundation

/// Everything the export reads from the vault, in plain structs, so the builder is pure and tested from fixtures.
/// PRIV-04: every table of her account that holds data she typed or her clients sent, not only clients, visits and
/// records. Signatures and scanned consent pages stay in the vault (as in the one-client export).
struct ExportSnapshot: Sendable {
    var profile: ProfessionalProfile?
    var clients: [Client] = []
    var tags: [Tag] = []
    var services: [Service] = []
    var appointments: [Appointment] = []
    var records: [TreatmentRecord] = []
    var photos: [(photo: Photo, data: PhotoData)] = []
    /// The photos in the avatar circles, hers and her clients' (PHOTO-1), with the other photos when she asks for them.
    var avatarPhotos: [(photo: AvatarPhoto, data: PhotoData)] = []
    /// The whole photo kept beside each avatar square (PHOTO-2), by owner: it is hers and her clients' data too.
    var avatarOriginals: [UUID: Data] = [:]
    var healthForms: [HealthForm] = []
    /// The answers of each health form, by form id, in the export's language.
    var formLines: [UUID: [ExportFormLine]] = [:]
    var consents: [ConsentRecord] = []
    var patchTests: [PatchTest] = []
    var incidents: [Incident] = []
    /// Her treatment plans, ended ones too (FT-02).
    var plans: [SessionPlan] = []
    var products: [Product] = []
    var credentials: [Credential] = []
    /// Which chats she opened with a message ready (kind and date, never the text).
    var messageLogs: [MessageLog] = []
    /// Every version of her own forms, the drafts she has not saved, the links made and the answers received (M2).
    var customForms: [CustomForm] = []
    var formDrafts: [CustomFormDraft] = []
    var formLinks: [FormLink] = []
    var formResponses: [FormResponse] = []
}
