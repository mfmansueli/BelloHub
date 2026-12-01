//
//  ProfessionEditViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ProfessionEditViewModel")
@MainActor
struct ProfessionEditViewModelTests {
    private func makeProfile() async throws -> ProfileService {
        let profile = ProfileService(vault: VaultService(repository: InMemoryClientRecordRepository()))
        try await profile.saveProfile(ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "en", professions: [.esthetician], createdAt: TestClock.now
        ))
        return profile
    }

    @Test("Starts with her professions; Save needs a change and at least one")
    func canSave() async throws {
        let model = ProfessionEditViewModel(profile: try await makeProfile())
        #expect(model.isSelected(.esthetician) && !model.canSave)
        model.toggle(.esthetician)
        #expect(!model.canSave, "at least one profession")
        model.toggle(.lash)
        #expect(model.canSave)
    }

    @Test("Save stores the new professions on her profile")
    func saves() async throws {
        let profile = try await makeProfile()
        let model = ProfessionEditViewModel(profile: profile)
        model.toggle(.lash)
        #expect(await model.saveAsync())
        #expect(profile.profile?.professions == [.esthetician, .lash])
        #expect(!model.canSave)
    }
}
