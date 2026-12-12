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

    @Test("Each tap saves the professions on her profile")
    func savesOnTap() async throws {
        let profile = try await makeProfile()
        let model = ProfessionEditViewModel(profile: profile)
        #expect(model.isSelected(.esthetician))

        await model.toggleAsync(.lash)
        #expect(profile.profile?.professions == [.esthetician, .lash])

        await model.toggleAsync(.esthetician)
        #expect(profile.profile?.professions == [.lash])
        #expect(!model.needsOne)
    }

    @Test("The last profession cannot be unchecked, and the list says so")
    func keepsOne() async throws {
        let profile = try await makeProfile()
        let model = ProfessionEditViewModel(profile: profile)

        await model.toggleAsync(.esthetician)

        #expect(model.needsOne)
        #expect(model.isSelected(.esthetician))
        #expect(profile.profile?.professions == [.esthetician])
    }
}
