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
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeCatalog(),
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

    @Test("E07: a profession whose services another one keeps says nothing")
    func professionOffWithoutDroppedPicks() {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        model.toggle(.hair)
        model.toggle(.esthetician)
        model.chooseFirstService("hair.cut")
        model.toggleService("est.glow")
        model.toggleService("shared.consult")
        // Only her hair picks are left; esthetician's own suggestions are no longer selected.
        let dropped = model.draft.selectedServiceKeys.subtracting(["hair.cut", "shared.consult"])
        #expect(dropped.isEmpty)

        model.toggle(.esthetician)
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

    @Test("E10: removing her own service is a toast whose Undo puts it back in its place")
    func customServiceUndo() throws {
        let toasts = ToastRig()
        let model = makeModel(toasts: toasts)
        let first = makeService(name: "Brow lamination")
        let second = makeService(name: "Lash lift")
        #expect(model.addCustomService(first))
        #expect(model.addCustomService(second))

        model.removeCustomService(id: first.id)
        #expect(model.draft.customServices.map(\.id) == [second.id])
        #expect(toasts.message == OnboardingFeedback.serviceRemoved.text && toasts.action == .undo)

        toasts.service.performAction()
        #expect(model.draft.customServices.map(\.id) == [first.id, second.id])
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
