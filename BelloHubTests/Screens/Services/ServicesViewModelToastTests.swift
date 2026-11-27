//
//  ServicesViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Services and Add-ons toasts (docs/plans/toasts.md S58-S62) and the delete dialog's unknown visit count (4.3).
@MainActor
@Suite("ServicesViewModel toasts")
struct ServicesViewModelToastTests {
    private let english = Locale(identifier: "en_US")

    private func makeService(_ name: String, position: Int = 0) -> Service {
        Service(name: name, category: "Facial", durationMinutes: 60, position: position)
    }

    private func makeDraft(_ name: String) -> ServiceDraft {
        var draft = ServiceDraft()
        draft.name = name
        draft.category = "Facial"
        return draft
    }

    @Test("Saving a service says Service saved")
    func saveSaysSaved() async {
        let probe = SettingsToastProbe()
        let model = ServicesViewModel(repository: FakeCatalogRepository(), locale: english, toasts: probe.service)
        await model.loadAsync()
        #expect(await model.save(makeDraft("Brows"), editing: nil))
        #expect(probe.kind == .done && probe.message == ServicesToast.saved.message)
    }

    @Test("Without a vault a save says it could not save instead of doing nothing")
    func saveWithoutVault() async {
        let model = ServicesViewModel(repository: nil, locale: english)
        #expect(await model.save(makeDraft("Brows"), editing: nil) == false)
        #expect(model.saveErrorMessage != nil)
    }

    @Test("A confirmed delete says it is done, with no Undo")
    func deleteSaysDeleted() async {
        let repository = FakeCatalogRepository()
        let brows = makeService("Brows")
        await repository.seed(services: [brows])
        let probe = SettingsToastProbe()
        let model = ServicesViewModel(repository: repository, locale: english, toasts: probe.service)
        await model.loadAsync()

        #expect(await model.delete(brows))
        #expect(probe.message == ServicesToast.deleted.message && probe.actionTitle == nil)
    }

    @Test("A failed switch from the list is a problem toast; Try again switches it")
    func switchFailureTryAgain() async {
        let repository = FakeCatalogRepository()
        let brows = makeService("Brows")
        await repository.seed(services: [brows])
        let probe = SettingsToastProbe()
        let model = ServicesViewModel(repository: repository, locale: english, toasts: probe.service)
        await model.loadAsync()
        await repository.setFailsWrites(true)

        await model.setActiveAsync(false, for: brows)
        #expect(model.services.first?.isActive == true && model.saveErrorMessage == nil)
        #expect(probe.kind == .problem && probe.message == SettingsToastText.saveFailed)
        #expect(probe.actionTitle == .tryAgain)

        await repository.setFailsWrites(false)
        probe.tapAction()
        #expect(await Wait.untilMain { model.services.first?.isActive == false })
    }

    @Test("When the visits cannot be read, the delete dialog says it could not check instead of none (S59)")
    func unknownVisitCount() async {
        let repository = FakeCatalogRepository()
        await repository.seed(services: [makeService("Brows")])
        await repository.setFailsAppointmentReads(true)
        let model = ServicesViewModel(repository: repository, locale: english)
        await model.loadAsync()
        #expect(model.upcomingVisitsUnknown && model.services.count == 1)

        await repository.setFailsAppointmentReads(false)
        await model.loadAsync()
        #expect(!model.upcomingVisitsUnknown)
    }

    @Test("Add-ons: a save and a list delete say so; a failed switch offers Try again")
    func addOnsToasts() async {
        let repository = FakeCatalogRepository()
        let probe = SettingsToastProbe()
        let model = AddOnsViewModel(repository: repository, locale: english, toasts: probe.service)
        await model.loadAsync()
        var draft = AddOnDraft()
        draft.name = "Mask"
        #expect(await model.save(draft, editing: nil))
        #expect(probe.message == AddOnsToast.saved.message)

        guard let mask = model.addOns.first else {
            Issue.record("the add-on was not saved")
            return
        }
        await repository.setFailsWrites(true)
        await model.setOfferedAsync(!mask.isOffered, for: mask)
        #expect(probe.kind == .problem && probe.actionTitle == .tryAgain)

        await repository.setFailsWrites(false)
        #expect(await model.delete(mask))
        #expect(probe.message == AddOnsToast.deleted.message && probe.actionTitle == nil)
    }
}
