//
//  OnboardingReturningTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// ENTRY-05: a setup for an account the server already knows (a reinstall, a new iPhone without her backup) says
/// welcome back and keeps her address; a first day, or no answer from the server, says nothing.
@MainActor
@Suite("Onboarding returning account")
struct OnboardingReturningTests {
    private final class Calls {
        var count = 0
    }

    private struct Rig {
        let model: OnboardingViewModel
        let bookingSetup: BookingSetupService
        let calls: Calls
    }

    private func makeRig(answer: AccountInfo?) throws -> Rig {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let bookingSetup = BookingSetupService(vault: vault)
        let calls = Calls()
        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: vault), regions: try RegionCatalog.loadBundled(),
            bookingSetup: bookingSetup, deviceTimeZoneID: "America/Sao_Paulo", now: { TestClock.now },
            accountCheck: { _, _ in
                calls.count += 1
                return answer
            },
            onFinished: {}
        )
        model.toggle(.hair)
        return Rig(model: model, bookingSetup: bookingSetup, calls: calls)
    }

    private func makeAccount(slug: String?, registrations: Int) -> AccountInfo {
        AccountInfo(
            uid: "uid-1", appAccountToken: "token", registrations: .init(count: registrations, freeLimit: 10),
            slug: slug
        )
    }

    @Test("A known account is welcomed back with her link, asked once, and her address goes into the booking setup")
    func returningKeepsHerAddress() async throws {
        let rig = try makeRig(answer: makeAccount(slug: "maria", registrations: 4))

        await rig.model.checkAccountAsync()
        await rig.model.checkAccountAsync()

        #expect(rig.calls.count == 1)
        #expect(rig.model.returningAccount != nil)
        #expect(rig.model.returningLink?.hasSuffix("/maria") == true)
        await rig.model.finishAsync()
        #expect(rig.bookingSetup.setup.slug == "maria")
    }

    @Test("Registered clients with no address are still a return, with no link")
    func returningWithoutAddress() async throws {
        let rig = try makeRig(answer: makeAccount(slug: nil, registrations: 2))
        await rig.model.checkAccountAsync()
        #expect(rig.model.returningAccount != nil && rig.model.returningLink == nil)
    }

    @Test("A first day, or no answer from the server, says nothing and stores Ready's suggested link (D115)")
    func firstDaySaysNothing() async throws {
        for answer in [makeAccount(slug: nil, registrations: 0), nil] as [AccountInfo?] {
            let rig = try makeRig(answer: answer)
            await rig.model.checkAccountAsync()
            #expect(rig.model.returningAccount == nil)
            #expect(!rig.model.keepsReturningLink)
            await rig.model.finishAsync()
            #expect(rig.bookingSetup.setup.slug == rig.model.readySlug)
        }
    }
}
