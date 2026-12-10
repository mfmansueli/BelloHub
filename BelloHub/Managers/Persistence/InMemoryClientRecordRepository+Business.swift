//
//  InMemoryClientRecordRepository+Business.swift
//  BelloHub
//

#if DEBUG
import Foundation

// MARK: - BusinessRepository

extension InMemoryClientRecordRepository {
    func profile() -> ProfessionalProfile? {
        storedProfile
    }

    func save(_ profile: ProfessionalProfile) {
        var stored = profile
        stored.updatedAt = clock()
        storedProfile = stored
        changes.notify()
    }

    func tags() -> [Tag] {
        tagsByID.values.sorted { ($0.position, $0.name) < ($1.position, $1.name) }
    }

    func save(_ tag: Tag) {
        tagsByID[tag.id] = tag
        changes.notify()
    }

    func save(_ tags: [Tag]) {
        tags.forEach { tagsByID[$0.id] = $0 }
        changes.notify()
    }

    func deleteTag(id: UUID) {
        tagsByID[id] = nil
        changes.notify()
    }

    func deleteTagRemovingFromClients(id: UUID) -> Int {
        var removed = 0
        for var client in clientsByID.values where client.tagIDs.contains(id) {
            client.tagIDs.removeAll { $0 == id }
            client.updatedAt = clock()
            clientsByID[client.id] = client
            removed += 1
        }
        tagsByID[id] = nil
        changes.notify()
        return removed
    }

    func recordTemplate() -> RecordTemplate? {
        storedTemplate
    }

    func save(_ template: RecordTemplate) {
        var stored = template
        stored.updatedAt = clock()
        storedTemplate = stored
        changes.notify()
    }

    func saveOnboarding(_ result: OnboardingResult) {
        let writes = SetupFold.writes(
            for: result, services: Array(servicesByID.values), tags: Array(tagsByID.values),
            hasTemplate: storedTemplate != nil
        )
        storedProfile = writes.profile
        writes.services.forEach { servicesByID[$0.id] = $0 }
        writes.tags.forEach { tagsByID[$0.id] = $0 }
        if let template = writes.template { storedTemplate = template }
        changes.notify()
    }
}
#endif
