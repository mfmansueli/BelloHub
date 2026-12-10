//
//  ClientModeViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientModeViewModel")
@MainActor
struct ClientModeViewModelTests {
    private func makeViewModel(
        _ form: CustomForm = makeClientModeConsent(), saver: FakeClientModeSaver = FakeClientModeSaver(),
        clock: MutableClock = MutableClock(formsNow), owner: @escaping @MainActor () async -> Bool = { true }
    ) -> ClientModeViewModel {
        ClientModeViewModel(
            request: makeClientModeRequest(form), saver: saver, confirmOwner: owner,
            locale: Locale(identifier: "en"), now: { clock.now }
        )
    }

    // MARK: - Consent

    @Test("A consent opens on its words; Sign files it in the record and ends on All set")
    func signsConsent() async {
        let saver = FakeClientModeSaver()
        let viewModel = makeViewModel(saver: saver)
        #expect(viewModel.stage == .consent)
        #expect(!viewModel.canSign)
        viewModel.setAgrees(true)
        viewModel.setName("Ana Costa")
        viewModel.openSignature(.consent)
        #expect(viewModel.isSigning)
        viewModel.finishSignature(tinySignaturePNG)
        #expect(viewModel.stage == .selfie)
        await viewModel.takeSelfie(Data([0xFF, 0xD8]))
        #expect(viewModel.stage == .consent)
        #expect(viewModel.canSign)
        await viewModel.sign()
        #expect(viewModel.stage == .done)
        #expect(viewModel.didSave)
        #expect(saver.consents.first?.source == .inPerson)
        #expect(saver.consents.first?.clientID == clientModeClientID)
    }

    @Test("A failed save keeps the screen and Try again files it")
    func retriesSave() async {
        let saver = FakeClientModeSaver()
        saver.failsSave = true
        let viewModel = makeViewModel(makeClientModeConsent(asksSelfie: false), saver: saver)
        viewModel.consentState = makeCompleteConsentState(selfie: false)
        await viewModel.sign()
        #expect(viewModel.saveState == .failed)
        #expect(viewModel.stage == .consent)
        saver.failsSave = false
        await viewModel.retrySave()
        #expect(viewModel.stage == .done)
        #expect(saver.consents.count == 1)
    }

    @Test("Cancel on the signature goes back with nothing changed")
    func cancelsSignature() {
        let viewModel = makeViewModel()
        viewModel.openSignature(.consent)
        viewModel.cancelSignature()
        #expect(viewModel.stage == .consent)
        #expect(viewModel.consentState.drawing == nil)
    }

    // MARK: - Form

    @Test("A form goes one question at a time, stops on a required one, and files the answer after the last")
    func fillsForm() async throws {
        let saver = FakeClientModeSaver()
        let viewModel = makeViewModel(makeClientModeForm(), saver: saver)
        #expect(viewModel.stage == .question(0))
        viewModel.goOn()
        #expect(viewModel.problem == .required)
        let yesNo = try #require(viewModel.question)
        viewModel.pick(FormOption.noID, in: yesNo)
        viewModel.goOn()
        viewModel.goOn()
        let photos = try #require(viewModel.question)
        #expect(photos.kind == .photoRequest)
        await viewModel.takePhoto(Data([9]), at: 0, for: photos)
        viewModel.goOn()
        let signature = try #require(viewModel.question)
        viewModel.writeSignerName("Ana Costa", for: signature)
        viewModel.openSignature(.question(signature.id))
        viewModel.finishSignature(tinySignaturePNG)
        #expect(viewModel.stage == .question(3))
        viewModel.goOn()
        #expect(await Wait.untilMain { viewModel.stage == .done })
        #expect(saver.filings.first?.photos.count == 1)
        #expect(saver.filings.first?.response.linkID == nil)
    }

    @Test("A photo that cannot be prepared says so and keeps nothing")
    func photoFails() async throws {
        let saver = FakeClientModeSaver()
        saver.failsPrepare = true
        let viewModel = makeViewModel(makeClientModeForm(), saver: saver)
        let photos = try #require(viewModel.steps.first { $0.kind == .photoRequest })
        await viewModel.takePhoto(Data([9]), at: 0, for: photos)
        #expect(viewModel.itemFailed)
        #expect(viewModel.answers.photos[photos.id] == nil)
    }

    // MARK: - Idle lock (F9h)

    @Test("Two minutes without a touch lock it; a touch starts the two minutes again")
    func idleLock() {
        let clock = MutableClock(formsNow)
        let viewModel = makeViewModel(clock: clock)
        clock.advance(by: 100)
        viewModel.noteActivity()
        clock.advance(by: 100)
        viewModel.checkIdle()
        #expect(!viewModel.isLocked)
        clock.advance(by: 20)
        viewModel.checkIdle()
        #expect(viewModel.isLocked)
    }

    @Test("The camera on screen never locks it")
    func cameraKeepsItOpen() {
        let clock = MutableClock(formsNow)
        let viewModel = makeViewModel(clock: clock)
        viewModel.isCapturing = true
        clock.advance(by: 600)
        viewModel.checkIdle()
        #expect(!viewModel.isLocked)
    }

    @Test("Continue with Face ID keeps what was done; a failed check stays locked")
    func continuesAfterLock() async {
        let clock = MutableClock(formsNow)
        let allows = OwnerAnswer()
        let viewModel = makeViewModel(clock: clock) { allows.value }
        viewModel.setName("Ana Costa")
        clock.advance(by: 120)
        viewModel.checkIdle()
        await viewModel.continueAfterLock()
        #expect(viewModel.isLocked && viewModel.ownerCheckFailed)
        allows.value = true
        await viewModel.continueAfterLock()
        #expect(!viewModel.isLocked && !viewModel.ownerCheckFailed)
        #expect(viewModel.consentState.name == "Ana Costa")
    }

    @Test("Start over clears everything without Face ID")
    func startsOver() {
        let clock = MutableClock(formsNow)
        let viewModel = makeViewModel(clock: clock) { false }
        viewModel.setName("Ana Costa")
        clock.advance(by: 120)
        viewModel.checkIdle()
        viewModel.startOver()
        #expect(!viewModel.isLocked)
        #expect(viewModel.consentState.name.isEmpty)
    }

    // MARK: - Hand back (F9f)

    @Test("Hand back ends only after her Face ID or passcode")
    func handsBack() async {
        let allows = OwnerAnswer()
        let viewModel = makeViewModel { allows.value }
        await viewModel.handBack()
        #expect(!viewModel.hasEnded && viewModel.ownerCheckFailed)
        allows.value = true
        await viewModel.handBack()
        #expect(viewModel.hasEnded && !viewModel.didSave)
    }
}

/// Her Face ID's answer, changed by a test between two checks.
@MainActor
private final class OwnerAnswer {
    var value = false
}
