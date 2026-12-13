//
//  VaultStorable+Models.swift
//  BelloHub
//

import Foundation

// How each domain type is stored: its kind, the columns that stay in the clear for queries, and the properties that
// are sealed (docs/05-DATA-MODEL.md section 1). One extension per type; the types themselves stay free of storage.

extension Client: VaultStorable {
    static var kind: VaultKind { .client }
    static var sensitiveKeys: Set<String> {
        ["importantNote", "allergies", "sensitivities", "preferences", "recurringRequests", "stopReason",
         "fieldEntries", "rememberedLines"]
    }

    var index: VaultIndex {
        VaultIndex(dateA: createdAt, textKey: name, statusRaw: isArchived ? "archived" : "active")
    }
}

extension Appointment: VaultStorable {
    static var kind: VaultKind { .appointment }
    static var sensitiveKeys: Set<String> {
        ["privateNote", "noteByClient", "cancellationReason", "atClientHome", "visitAddress"]
    }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: serviceID, dateA: startsAt, dateB: endsAt,
                   textKey: serviceName, statusRaw: status.rawValue)
    }
}

extension Service: VaultStorable {
    static var kind: VaultKind { .service }

    var index: VaultIndex {
        VaultIndex(textKey: name, statusRaw: isActive ? "active" : "inactive")
    }
}

extension TreatmentRecord: VaultStorable {
    static var kind: VaultKind { .treatmentRecord }
    static var sensitiveKeys: Set<String> {
        ["notes", "technique", "productsUsed", "resultDetail", "reaction", "aftercare", "nextSessionSuggestion",
         "nextVisitReminder", "fieldEntries", "addOns"]
    }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: appointmentID, dateA: createdAt, dateB: lockedAt,
                   textKey: serviceName, statusRaw: result.rawValue)
    }
}

extension SharedEntry: VaultStorable {
    static var kind: VaultKind { .sharedEntry }
    static var sensitiveKeys: Set<String> { ["key", "payload"] }

    var index: VaultIndex {
        VaultIndex(dateA: updatedAt, textKey: namespace)
    }
}

extension RecordConflict: VaultStorable {
    static var kind: VaultKind { .recordConflict }
    static var sensitiveKeys: Set<String> { ["other"] }

    var index: VaultIndex {
        VaultIndex(ownerID: recordID, dateA: replacedAt)
    }
}

extension RecordCorrection: VaultStorable {
    static var kind: VaultKind { .correction }
    static var sensitiveKeys: Set<String> { ["oldValue", "newValue", "reason"] }

    var index: VaultIndex {
        VaultIndex(ownerID: recordID, dateA: createdAt, textKey: fieldKey)
    }
}

extension Incident: VaultStorable {
    static var kind: VaultKind { .incident }
    static var sensitiveKeys: Set<String> { ["symptoms", "area", "actionTaken", "followUp"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: recordID, dateA: occurredAt, dateB: lockedAt,
                   statusRaw: severity.rawValue)
    }
}

extension ClientCheckin: VaultStorable {
    static var kind: VaultKind { .checkin }
    static var sensitiveKeys: Set<String> { ["feeling", "note"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: recordID, dateA: sentAt, textKey: sourceID)
    }
}

extension Photo: VaultStorable {
    static var kind: VaultKind { .photo }
    static var sensitiveKeys: Set<String> { ["captureSettings"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: recordID, dateA: takenAt, statusRaw: kind.rawValue)
    }
}

extension ClientFile: VaultStorable {
    static var kind: VaultKind { .clientFile }
    static var sensitiveKeys: Set<String> { ["label", "document"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: recordID, dateA: createdAt,
                   statusRaw: fromClient ? "fromClient" : "kept")
    }
}

extension AvatarPhoto: VaultStorable {
    static var kind: VaultKind { .avatarPhoto }

    var index: VaultIndex {
        VaultIndex(ownerID: ownerID, dateA: updatedAt)
    }
}

extension HealthForm: VaultStorable {
    static var kind: VaultKind { .healthForm }
    static var sensitiveKeys: Set<String> { ["answers", "minorName", "details"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, dateA: signedAt, textKey: importedFromItemID)
    }
}

extension ConsentRecord: VaultStorable {
    /// The raw value stays `consent` (part of the sealing's associated data); records from before D55 read fine.
    static var kind: VaultKind { .consent }
    /// D188: the names and the signature of a consent by link are the client's data, sealed like the paper's photo.
    static var sensitiveKeys: Set<String> {
        ["label", "note", "document", "signedName", "guardian", "signature", "initials", "allowsImageUse"]
    }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, dateA: effectiveDate, statusRaw: kind.rawValue)
    }
}

extension SessionPlan: VaultStorable {
    static var kind: VaultKind { .sessionPlan }
    /// Her name for the plan can say what it treats, and the notes are hers: both sealed. Plans stored before these
    /// keys were sealed read fine (the clear part still holds the name).
    static var sensitiveKeys: Set<String> { ["name", "notes"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: serviceID, dateA: startDate, textKey: serviceName,
                   statusRaw: ending?.rawValue ?? "active")
    }
}

extension RegistrationLedgerEntry: VaultStorable {
    static var kind: VaultKind { .registration }

    var index: VaultIndex {
        VaultIndex(dateA: registeredAt)
    }
}

extension ProfessionalProfile: VaultStorable {
    static var kind: VaultKind { .profile }

    var index: VaultIndex {
        VaultIndex(dateA: createdAt, textKey: displayName)
    }
}

extension Tag: VaultStorable {
    static var kind: VaultKind { .tag }

    var index: VaultIndex {
        VaultIndex(textKey: name)
    }
}

extension RecordTemplate: VaultStorable {
    static var kind: VaultKind { .recordTemplate }

    var index: VaultIndex {
        VaultIndex(dateA: updatedAt)
    }
}

extension SavedOption: VaultStorable {
    static var kind: VaultKind { .savedOption }
    static var sensitiveKeys: Set<String> { ["name"] }

    var index: VaultIndex {
        VaultIndex(dateA: createdAt, statusRaw: context.rawValue)
    }
}
