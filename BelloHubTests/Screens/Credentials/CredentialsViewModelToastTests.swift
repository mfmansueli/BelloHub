//
//  CredentialsViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The credentials toasts (docs/plans/toasts.md S27-S30): the editor sheet's save and the delete land on the list, the
/// registration field says Saved, and the switch and the field offer Try again when a write fails.
@Suite("CredentialsViewModel toasts")
@MainActor
struct CredentialsViewModelToastTests {
    private func make(
        _ repository: FakeCatalogRepository? = FakeCatalogRepository()
    ) async -> (CredentialsViewModel, SettingsToastProbe) {
        let probe = SettingsToastProbe()
        let model = CredentialsViewModel(
            repository: repository, locale: Locale(identifier: "en_US"),
            timeZone: TimeZone(identifier: "UTC") ?? .current, toasts: probe.service, now: { TestClock.now }
        )
        await model.loadAsync()
        return (model, probe)
    }

    private func draft(_ title: String) -> CredentialDraft {
        var draft = CredentialDraft()
        draft.title = title
        return draft
    }

    @Test("A saved credential says Credential saved")
    func saved() async {
        let (model, probe) = await make()
        #expect(await model.save(draft("Biosafety training"), editing: nil))
        #expect(probe.kind == .done && probe.message == CredentialsToast.saved.message && probe.actionTitle == nil)
    }

    @Test("A failed save keeps the sheet open and says so in a problem toast")
    func saveFailure() async {
        let repository = FakeCatalogRepository()
        let (model, probe) = await make(repository)
        await repository.setFailsWrites(true)
        #expect(await model.save(draft("Biosafety training"), editing: nil) == false)
        #expect(probe.kind == .problem && probe.message == CredentialsToast.notSaved.message)
        #expect(model.saveErrorMessage == nil && model.trainings.isEmpty)
    }

    @Test("Without a vault the Save button says it could not save, instead of doing nothing")
    func noRepository() async {
        let (model, probe) = await make(nil)
        #expect(await model.save(draft("Biosafety training"), editing: nil) == false)
        #expect(probe.kind == .problem && probe.message == CredentialsToast.notSaved.message)
    }

    @Test("A draft with an issue raises no toast: the form shows why")
    func issueSaysNothing() async {
        let (model, probe) = await make()
        #expect(await model.save(draft(""), editing: nil) == false)
        #expect(probe.current == nil)
    }

    @Test("A deleted credential says Credential deleted, with no Undo (it was confirmed)")
    func deleted() async throws {
        let repository = FakeCatalogRepository()
        await repository.seed(credentials: [Credential(title: "A", showOnBookingPage: true, position: 0)])
        let (model, probe) = await make(repository)
        #expect(await model.delete(try #require(model.trainings.first)))
        #expect(probe.kind == .done && probe.message == CredentialsToast.deleted.message && probe.actionTitle == nil)
    }

    @Test("A failed switch offers Try again, which shows them on the page as she chose")
    func switchTryAgain() async {
        let repository = FakeCatalogRepository()
        await repository.seed(credentials: [Credential(title: "A", showOnBookingPage: true, position: 0)])
        let (model, probe) = await make(repository)
        await repository.setFailsWrites(true)
        await model.setShowsOnPageAsync(false)
        #expect(model.showsOnPage && model.saveErrorMessage == nil)
        #expect(probe.kind == .problem && probe.message == SettingsToastText.saveFailed)
        #expect(probe.actionTitle == .tryAgain)

        await repository.setFailsWrites(false)
        probe.tapAction()

        #expect(await Wait.untilMain { !model.showsOnPage })
        #expect(await repository.storedCredentials().first?.showOnBookingPage == false)
    }

    @Test("A stored registration number says Saved; leaving it unchanged says nothing")
    func registrationSaved() async {
        let (model, probe) = await make()
        model.registrationText = "COREN 123"
        await model.commitRegistrationAsync()
        #expect(probe.kind == .done && probe.message == SettingsToastText.saved)
        probe.service.dismiss()
        await model.commitRegistrationAsync()
        #expect(probe.current == nil)
    }

    @Test("A registration that could not be stored offers Try again with the same number")
    func registrationTryAgain() async {
        let repository = FakeCatalogRepository()
        let (model, probe) = await make(repository)
        await repository.setFailsWrites(true)
        model.registrationText = "COREN 123"
        await model.commitRegistrationAsync()
        #expect(probe.kind == .problem && probe.actionTitle == .tryAgain && model.saveErrorMessage == nil)

        await repository.setFailsWrites(false)
        probe.tapAction()

        #expect(await Wait.untilMain { model.registration?.registrationNumber == "COREN 123" })
        #expect(await repository.storedCredentials().map(\.registrationNumber) == ["COREN 123"])
    }
}
