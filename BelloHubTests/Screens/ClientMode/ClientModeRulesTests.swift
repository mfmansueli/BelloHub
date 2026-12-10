//
//  ClientModeRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientModeRules")
struct ClientModeRulesTests {
    // MARK: - Idle

    @Test("It locks two minutes after the last touch, not a second before, and never when the clock goes back")
    func idle() {
        let last = formsNow
        #expect(!ClientModeRules.isIdle(lastActivity: last, now: last.addingTimeInterval(119)))
        #expect(ClientModeRules.isIdle(lastActivity: last, now: last.addingTimeInterval(120)))
        #expect(!ClientModeRules.isIdle(lastActivity: last, now: last.addingTimeInterval(-600)))
        #expect(ClientModeRules.isIdle(lastActivity: last, now: last.addingTimeInterval(5), limit: 5))
    }

    // MARK: - Consent

    @Test("Missing lists the tick, the name, the signature and the selfie, in the screen's order")
    func missingInOrder() throws {
        let consent = try #require(makeClientModeConsent().consent)
        #expect(ClientModeRules.missing(ClientModeConsentState(), consent: consent)
            == [.agreement, .name, .signature, .selfie])
        #expect(ClientModeRules.missing(makeCompleteConsentState(), consent: consent).isEmpty)
    }

    @Test("A blank name is still missing")
    func blankName() throws {
        let consent = try #require(makeClientModeConsent().consent)
        var state = makeCompleteConsentState()
        state.name = "   "
        #expect(ClientModeRules.missing(state, consent: consent) == [.name])
    }

    @Test("Without a selfie asked, Sign lights with the tick, the name and the signature")
    func noSelfie() throws {
        let consent = try #require(makeClientModeConsent(asksSelfie: false).consent)
        let state = makeCompleteConsentState(selfie: false)
        #expect(ClientModeRules.canSign(state, consent: consent))
        #expect(!ClientModeRules.goesToSelfie(state, consent: consent))
    }

    @Test("Initials are missing until every page is initialled (D227)")
    func initials() throws {
        let consent = try #require(makeClientModeConsent(
            asksSelfie: false, pages: [clientModePage, clientModePage], asksInitials: true
        ).consent)
        var state = makeCompleteConsentState(selfie: false)
        state.initialled = [0: formsNow]
        #expect(ClientModeRules.missing(state, consent: consent) == [.initials])
        state.initialled[1] = formsNow
        #expect(ClientModeRules.canSign(state, consent: consent))
    }

    @Test("The image-use tick is never missing: she may sign without it")
    func imageUseOptional() throws {
        let consent = try #require(makeClientModeConsent(imageUse: "Photos of my treatment.").consent)
        var state = makeCompleteConsentState()
        state.allowsImageUse = false
        #expect(ClientModeRules.canSign(state, consent: consent))
    }

    @Test("After the signature it goes to the selfie only when one is asked and not taken")
    func goesToSelfie() throws {
        let consent = try #require(makeClientModeConsent().consent)
        var state = makeCompleteConsentState(selfie: false)
        #expect(ClientModeRules.goesToSelfie(state, consent: consent))
        state.selfie = Data([1])
        #expect(!ClientModeRules.goesToSelfie(state, consent: consent))
    }

    // MARK: - Questions

    @Test("The steps leave the section headings out; each question knows its part")
    func stepsAndParts() {
        let page = PublicForm(makeClientModeForm())
        let steps = ClientModeRules.steps(of: page)
        #expect(steps.map(\.id) == [makeID(822), makeID(823), makeID(825), makeID(826)])
        #expect(ClientModeRules.part(of: makeID(822), in: page) == .init(number: 1, total: 2, heading: "About you"))
        #expect(ClientModeRules.part(of: makeID(826), in: page) == .init(number: 2, total: 2, heading: "Today"))
    }

    @Test("A form of one part names no part")
    func onePart() {
        let form = CustomForm(
            formID: makeID(830), title: "Quick",
            questions: [CustomFormQuestion(id: makeID(831), text: "Name?", kind: .text)], createdAt: formsNow
        )
        #expect(ClientModeRules.part(of: makeID(831), in: PublicForm(form)) == nil)
    }

    @Test("Continue stops on a required question with no answer, never on an optional one")
    func requiredProblem() throws {
        let page = PublicForm(makeClientModeForm())
        let yesNo = try #require(page.questions.first { $0.id == makeID(822) })
        let optional = try #require(page.questions.first { $0.id == makeID(823) })
        var answers = ClientModeAnswers()
        #expect(ClientModeRules.problem(of: yesNo, in: answers, locale: .en) == .required)
        #expect(ClientModeRules.problem(of: optional, in: answers, locale: .en) == nil)
        answers.pick(FormOption.yesID, in: yesNo)
        #expect(ClientModeRules.problem(of: yesNo, in: answers, locale: .en) == nil)
    }

    @Test("A required photo request needs one photo; a signature step needs the name and the drawing")
    func requestsAndSignature() throws {
        let page = PublicForm(makeClientModeForm())
        let photos = try #require(page.questions.first { $0.id == makeID(825) })
        let signature = try #require(page.questions.first { $0.id == makeID(826) })
        var answers = ClientModeAnswers()
        #expect(ClientModeRules.problem(of: photos, in: answers, locale: .en) == .required)
        answers.photos[photos.id] = [0: clientModePhoto]
        #expect(ClientModeRules.problem(of: photos, in: answers, locale: .en) == nil)
        answers.signatures[signature.id] = ClientModeSignature(name: "Ana Costa", drawing: nil)
        #expect(ClientModeRules.problem(of: signature, in: answers, locale: .en) == .signature)
        answers.signatures[signature.id]?.drawing = tinySignaturePNG
        #expect(ClientModeRules.problem(of: signature, in: answers, locale: .en) == nil)
    }

    @Test("A typed number that is not one stops Continue even when optional")
    func number() {
        let question = CustomFormQuestion(id: makeID(840), text: "Hours of sleep", kind: .number, isRequired: false)
        let form = CustomForm(formID: makeID(841), title: "Sleep", questions: [question], createdAt: formsNow)
        let step = PublicForm(form).questions[0]
        var answers = ClientModeAnswers()
        answers.texts[step.id] = "eight"
        #expect(ClientModeRules.problem(of: step, in: answers, locale: .en) == .number)
        answers.texts[step.id] = "8"
        #expect(ClientModeRules.problem(of: step, in: answers, locale: .en) == nil)
    }

    @Test("The first name is the first word; a single word stays whole")
    func firstName() {
        #expect(ClientModeRules.firstName(of: "  Ana Costa ") == "Ana")
        #expect(ClientModeRules.firstName(of: "Marina") == "Marina")
        #expect(ClientModeRules.firstName(of: "") == "")
    }
}

private extension Locale {
    static let en = Locale(identifier: "en")
}
