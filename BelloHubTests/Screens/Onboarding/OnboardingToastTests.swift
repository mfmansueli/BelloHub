//
//  OnboardingToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The setup's toasts (docs/plans/toasts.md 2.2, E07 to E11), with a real `ToastService`.
@MainActor
@Suite("Onboarding toasts")
struct OnboardingToastTests {
    @MainActor
    final class Calls {
        var finished = 0
        var bookingSetupNotSaved = 0
    }

    private func makeModel(
        toasts: ToastRig, vaultAvailable: Bool = true, calls: Calls = Calls()
    ) -> OnboardingViewModel {
        let vault = VaultService(repository: vaultAvailable ? InMemoryClientRecordRepository() : nil)
        return OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: vault),
            now: { TestClock.now }, toasts: toasts.service,
            onBookingSetupNotSaved: { calls.bookingSetupNotSaved += 1 }, onFinished: { calls.finished += 1 }
        )
    }

    private func makeService(name: String = "Brow lamination") -> DraftService {
        var service = DraftService()
        service.name = name
        service.category = "Brows"
        return service
    }

    @Test("E07: turning a profession off that took its services says so, and Undo puts the profession and picks back")
    func professionOffUndo() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        model.toggle(.esthetician)
        model.toggle(.hair)
        #expect(toasts.current == nil, "turning a profession on is shown by the card itself")
        let before = model.draft
        #expect(before.selectedServiceKeys.contains("hair.cut"))

        model.toggle(.hair)
        #expect(!model.draft.selectedServiceKeys.contains("hair.cut"))
        #expect(toasts.message == OnboardingFeedback.servicesTakenOff.text && toasts.kind == .done)
        #expect(toasts.action == .undo)

        toasts.service.performAction()
        #expect(model.draft == before)
        #expect(toasts.announcer.lines.last == OnboardingFeedback.putBack.text)
    }

    @Test("E07: a profession with no service picked says nothing when turned off")
    func professionOffWithoutDroppedPicks() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        model.toggle(.esthetician)
        model.toggle(.hair)
        model.toggleService(try #require(model.serviceList.row(.suggestion("hair.cut"))))
        #expect(!model.draft.selectedServiceKeys.contains("hair.cut"))

        model.toggle(.hair)
        #expect(toasts.current == nil)
    }

    @Test("E07: an Undo after another change keeps that change and still brings the profession back")
    func professionUndoAfterAnotherChange() {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        model.toggle(.esthetician)
        model.toggle(.hair)
        model.toggle(.hair)
        model.setBusinessName("Studio M")

        toasts.service.performAction()
        #expect(model.draft.professions.contains(.hair))
        #expect(model.draft.selectedServiceKeys.contains("hair.cut"))
        #expect(model.draft.businessName == "Studio M")
    }

    @Test("E07: an edit she had switched off goes with its profession, so it is said too, and Undo brings it back")
    func professionOffTakesAnEdit() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        model.toggle(.esthetician)
        model.toggle(.hair)
        let row = try #require(model.serviceList.row(.suggestion("hair.cut")))
        var edited = row.service
        edited.priceAmount = 90
        #expect(model.saveService(edited, for: row))
        model.toggleService(try #require(model.serviceList.row(.suggestion("hair.cut"))))

        model.toggle(.hair)
        #expect(model.draft.edits.isEmpty && toasts.action == .undo)
        model.setBusinessName("Studio M")
        toasts.service.performAction()
        let back = try #require(model.serviceList.row(.suggestion("hair.cut")))
        #expect(back.service.priceAmount == 90 && !back.isChosen, "as she left it, not as it starts")
        #expect(model.draft.businessName == "Studio M")
    }

    @Test("E10: removing her own service is a toast whose Undo puts it back in its place")
    func customServiceUndo() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        let first = makeService(name: "Brow lamination")
        let second = makeService(name: "Lash lift")
        #expect(model.addCustomService(first))
        #expect(model.addCustomService(second))

        let row = try #require(model.serviceList.row(.own(first.id)))
        model.removeService(row)
        #expect(model.draft.customServices.map(\.id) == [second.id])
        #expect(toasts.message == OnboardingFeedback.serviceRemoved.text && toasts.action == .undo)

        toasts.service.performAction()
        #expect(model.draft.customServices.map(\.id) == [second.id, first.id])
        #expect(toasts.announcer.lines.last == OnboardingFeedback.putBack.text)
    }

    @Test("Another country's list is said once, on the Services step, and only when she had seen a list before")
    func countryChanged() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        let regions = try RegionCatalog.loadBundled()
        model.toggle(.esthetician)
        model.setRegion(try #require(regions.preset(for: "PT")))
        model.servicesShown()
        #expect(toasts.current == nil, "the first list is nothing new")

        model.setRegion(try #require(regions.preset(for: "ES")))
        #expect(toasts.current == nil, "the step says it, where the list is")
        model.servicesShown()
        #expect(toasts.message == OnboardingFeedback.suggestionsUpdated.text)
        #expect(toasts.kind == .done)

        toasts.service.dismiss()
        model.servicesShown()
        #expect(toasts.current == nil)
    }

    @Test("When some of her picks do not exist in the new country, the line on the step says it and no toast does")
    func countryChangedWithDroppedPicks() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        let regions = try RegionCatalog.loadBundled()
        model.toggle(.esthetician)
        model.toggleService(try #require(model.serviceList.row(.suggestion("est.peel"))))
        model.servicesShown()

        model.setRegion(try #require(regions.preset(for: "ES")))
        model.servicesShown()
        #expect(model.draft.droppedServiceNames == ["Chemical Peel", "Consultation"])
        #expect(toasts.current == nil)
    }

    @Test("Prices lost to another currency are said once, on the Services step")
    func countryChangedWithoutPrices() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        let regions = try RegionCatalog.loadBundled()
        model.toggle(.esthetician)
        model.setRegion(try #require(regions.preset(for: "PT")))
        model.servicesShown()
        var priced = makeService()
        priced.priceAmount = 100
        #expect(model.addCustomService(priced))

        model.setRegion(try #require(regions.preset(for: "BR")))
        model.servicesShown()
        #expect(toasts.message == OnboardingFeedback.suggestionsUpdatedWithoutPrices.text)
        #expect(model.draft.clearedPrices == nil)
        toasts.service.dismiss()
        model.servicesShown()
        #expect(toasts.current == nil)
    }

    @Test("E09: a service the rules refuse is not added and the toast says so")
    func customServiceRefused() {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)

        #expect(!model.addCustomService(DraftService()))
        #expect(model.draft.customServices.isEmpty)
        #expect(toasts.message == OnboardingFeedback.serviceNotAdded.text && toasts.kind == .problem)
    }

    @Test("E11: a workspace that cannot be saved is a problem toast with Try again, and the setup stays")
    func finishFailure() async {
        let toasts = ToastRig()
        let calls = Calls()
        let model = makeModel(toasts: toasts, vaultAvailable: false, calls: calls)
        model.toggle(.hair)

        await model.finishAsync()
        #expect(calls.finished == 0)
        #expect(model.errorMessage != nil)
        #expect(toasts.message == OnboardingFeedback.finishFailed.text && toasts.kind == .problem)
        #expect(toasts.action == .tryAgain)
    }

    @Test("E11: a setup with nothing for Booking page finishes without the booking-page notice")
    func finishWithoutBookingSetup() async {
        let toasts = ToastRig()
        let calls = Calls()
        let model = makeModel(toasts: toasts, calls: calls)
        model.toggle(.hair)

        await model.finishAsync()
        #expect(calls.finished == 1)
        #expect(calls.bookingSetupNotSaved == 0)
        #expect(toasts.current == nil)
    }

    @Test("Every setup toast has words, and only the booking-page notice asks for attention")
    func feedbackKinds() {
        for feedback in OnboardingFeedback.allCases {
            #expect(!feedback.text.isEmpty)
        }
        #expect(OnboardingFeedback.bookingSetupNotSaved.feedback == .needsAttention)
        #expect(OnboardingFeedback.finishFailed.feedback.toastKind == .problem)
        #expect(OnboardingFeedback.serviceRemoved.feedback.toastKind == .done)
    }
}
