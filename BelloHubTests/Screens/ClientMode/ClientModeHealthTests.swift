//
//  ClientModeHealthTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientModeHealth (Update here, D252)")
@MainActor
struct ClientModeHealthTests {
    private struct Setup {
        let catalog: HealthFormCatalog
        let template: HealthFormTemplate
        let yesNo: String
        let choices: String
        let option: String
    }

    private func setup() throws -> Setup {
        let catalog = try BundleHealthFormCatalogProvider().catalog(for: .en)
        let keys = HealthFormTemplateRules.defaultKeys(in: catalog, for: [.esthetician])
        let yesNo = try #require(keys.first { catalog.question(for: $0)?.kind == .yesNo })
        let choices = try #require(keys.first { catalog.question(for: $0)?.kind == .choices })
        let option = try #require(catalog.question(for: choices)?.options.first?.key)
        let template = HealthFormTemplate(version: 3, questionKeys: keys, reviewEveryMonths: 6, createdAt: formsNow)
        return Setup(catalog: catalog, template: template, yesNo: yesNo, choices: choices, option: option)
    }

    private func last(_ setup: Setup) -> HealthForm {
        HealthForm(
            id: makeID(970), clientID: clientModeClientID, formVersion: 2, filledBy: .client, isForMinor: false,
            signedAt: formsNow, importedFromItemID: nil,
            answers: [setup.yesNo: .yes, setup.choices: .choices([setup.option, "retired"])], minorName: nil,
            details: [setup.yesNo: "Latex"]
        )
    }

    private func make(_ setup: Setup, last: HealthForm?) throws -> ClientModeHealth {
        try #require(ClientModeHealth.make(
            HealthUpdateSnapshot(template: setup.template, catalog: setup.catalog, last: last),
            title: "Health form", noneLabel: "None", now: formsNow
        ))
    }

    @Test("Every question she asks today, with the last answers in place; a choice no longer offered is dropped")
    func prefills() throws {
        let setup = try setup()
        let health = try make(setup, last: last(setup))
        #expect(health.form.title == "Health form")
        #expect(health.form.questions.count == setup.template.allQuestionKeys.count)
        #expect(health.version == 3)
        let expected: [String: HealthAnswer] = [setup.yesNo: .yes, setup.choices: .choices([setup.option])]
        #expect(health.healthAnswers(from: health.prefill) == expected)
        #expect(try make(setup, last: nil).prefill == ClientModeAnswers())
    }

    @Test("D364: \"Update here\" asks in her order, her questions among the app's")
    func followsHerOrder() throws {
        let setup = try setup()
        let keloids = HealthOwnQuestion(key: "own.k", prompt: "Have you had keloids?", kind: .yesNo)
        let keys = [setup.choices, "own.k", setup.yesNo]
        let template = HealthFormTemplate(
            version: 4, questionKeys: keys, reviewEveryMonths: 6, createdAt: formsNow, ownQuestions: [keloids]
        )
        let health = try #require(ClientModeHealth.make(
            HealthUpdateSnapshot(template: template, catalog: setup.catalog, last: nil),
            title: "Health form", noneLabel: "None", now: formsNow
        ))
        #expect(health.form.questions.compactMap { health.keys[$0.id] } == keys)
    }

    @Test("Filed as a new health form by the client: the details stay only beside a yes still answered yes")
    func files() throws {
        let setup = try setup()
        let health = try make(setup, last: last(setup))
        let kept = health.filing(health.prefill, clientID: clientModeClientID, id: makeID(971), now: formsNow)
        #expect(kept.filledBy == .client)
        #expect(kept.formVersion == 3)
        #expect(kept.details == [setup.yesNo: "Latex"])
        var changed = health.prefill
        let yesNoID = try #require(health.keys.first { $0.value == setup.yesNo }?.key)
        changed.choices[yesNoID] = [FormOption.noID]
        let filed = health.filing(changed, clientID: clientModeClientID, id: makeID(972), now: formsNow)
        #expect(filed.answers[setup.yesNo] == .no)
        #expect(filed.details == nil)
    }

    @Test("Nothing to ask when no question of hers is known to this build")
    func nothingToAsk() throws {
        let setup = try setup()
        let unknown = HealthFormTemplate(
            version: 1, questionKeys: ["not-a-key"], reviewEveryMonths: 6, createdAt: formsNow
        )
        #expect(ClientModeHealth.make(
            HealthUpdateSnapshot(template: unknown, catalog: setup.catalog, last: nil),
            title: "Health form", noneLabel: "None", now: formsNow
        ) == nil)
    }

    @Test("Client mode starts on the last answers and files a health form, not an answer to her forms")
    func viewModelFiles() async throws {
        let setup = try setup()
        let health = try make(setup, last: last(setup))
        let saver = FakeClientModeSaver()
        let viewModel = ClientModeViewModel(
            request: ClientModeRequest(clientID: clientModeClientID, clientName: "Ana Costa", health: health),
            saver: saver, confirmOwner: { true }, locale: Locale(identifier: "en"), now: { formsNow }
        )
        #expect(viewModel.answers == health.prefill)
        await viewModel.finishForm()
        #expect(viewModel.stage == .done)
        #expect(saver.healthForms.count == 1)
        #expect(saver.healthForms.first?.answers[setup.yesNo] == .yes)
        #expect(saver.filings.isEmpty)
    }
}
