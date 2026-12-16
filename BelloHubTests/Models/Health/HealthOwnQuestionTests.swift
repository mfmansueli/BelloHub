//
//  HealthOwnQuestionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her own health questions (12.2): stored only when she has some, a change makes a new version, the booking page
/// and the answer list read them like catalog questions.
@Suite("HealthOwnQuestion")
struct HealthOwnQuestionTests {
    private func template(own: [HealthOwnQuestion] = [], version: Int = 1) -> HealthFormTemplate {
        HealthFormTemplate(version: version, questionKeys: ["allergies"], reviewEveryMonths: 12,
                           createdAt: TestClock.now, ownQuestions: own)
    }

    private let keloids = HealthOwnQuestion(key: "own.k", prompt: "Have you had keloids?", kind: .yesNo)

    @Test("A template without her questions keeps its stored shape, and an old one reads with none")
    func codable() throws {
        let plain = try JSONEncoder().encode(template())
        #expect(String(bytes: plain, encoding: .utf8)?.contains("ownQuestions") == false)
        #expect(try JSONDecoder().decode(HealthFormTemplate.self, from: plain).ownQuestions.isEmpty)

        let withOwn = template(own: [keloids])
        let data = try JSONEncoder().encode(withOwn)
        #expect(try JSONDecoder().decode(HealthFormTemplate.self, from: data) == withOwn)
    }

    @Test("Adding, changing or removing her question makes the next version; a stored version keeps its own")
    func versions() {
        let catalog = makeHealthCatalog()
        let current = template()
        let added = HealthFormTemplateRules.edited(current, asking: ["allergies"], reviewEveryMonths: 12,
                                                   ownQuestions: [keloids], in: catalog, now: TestClock.now)
        #expect(added.version == 2 && added.ownQuestions == [keloids])
        let same = HealthFormTemplateRules.edited(added, asking: ["allergies"], reviewEveryMonths: 12,
                                                  in: catalog, now: TestClock.now)
        #expect(same == added)
        #expect(!HealthFormTemplateRules.accepts(template(own: [keloids], version: 2), over: template(version: 2)))
    }

    @Test("Cleaning drops an empty question and asks a choices question with one choice as text")
    func cleaned() {
        let cleaned = HealthFormTemplateRules.cleaned([
            HealthOwnQuestion(key: "own.a", prompt: "  ", kind: .yesNo),
            HealthOwnQuestion(key: "own.b", prompt: " Skin? ", kind: .choices,
                              options: [HealthOption(key: "o1", name: "dry"), HealthOption(key: "o2", name: " ")])
        ])
        #expect(cleaned.map(\.prompt) == ["Skin?"] && cleaned.first?.kind == .text)
    }

    @Test("The booking page asks her questions after the catalog's, in her words in every language")
    func intake() throws {
        let catalog = makeHealthCatalog()
        let choices = HealthOwnQuestion(key: "own.s", prompt: "Skin type?", kind: .choices, options: [
            HealthOption(key: "o1", name: "dry"), HealthOption(key: "o2", name: "oily")
        ])
        let publication = HealthFormPublication(
            template: template(own: [keloids, choices]), catalogs: [.en: catalog, .ptBR: catalog],
            noneLabels: [:]
        )
        let intake = try #require(PublishPayloads.intake(publication, locales: [.en, .ptBR]))
        let questions = intake.template.questions
        #expect(questions.map(\.key) == ["allergies", "own.k", "own.s"])
        #expect(questions[1].kind == "yesNo" && questions[1].label == ["en": keloids.prompt, "pt-BR": keloids.prompt])
        #expect(questions[2].kind == "multiChoice" && questions[2].options?.map(\.value) == ["o1", "o2"])
    }

    @Test("D364: the booking page asks the questions in her order, hers among the app's")
    func intakeFollowsHerOrder() throws {
        let catalog = makeHealthCatalog()
        let choices = HealthOwnQuestion(key: "own.s", prompt: "Skin type?", kind: .text)
        var mixed = template(own: [keloids, choices])
        mixed.questionKeys = ["own.s", "allergies", "own.k"]
        let publication = HealthFormPublication(template: mixed, catalogs: [.en: catalog], noneLabels: [:])
        let intake = try #require(PublishPayloads.intake(publication, locales: [.en]))
        #expect(intake.template.questions.map(\.key) == ["own.s", "allergies", "own.k"])
    }

    @Test("D235: the page's health form carries no consent: the booking never asks for a signature")
    func intakeHasNoConsent() throws {
        let publication = HealthFormPublication(
            template: template(own: [keloids]), catalogs: [.en: makeHealthCatalog()], noneLabels: [:]
        )
        let intake = try #require(PublishPayloads.intake(publication, locales: [.en]))
        let json = String(bytes: try JSONEncoder().encode(intake), encoding: .utf8) ?? ""
        #expect(json.contains("template") && !json.contains("consent"))
    }

    @Test("Required (12.2) is stored only when on, reads as off in a question stored before it, and survives cleaning")
    func requiredStored() throws {
        let plain = try JSONEncoder().encode(keloids)
        #expect(String(bytes: plain, encoding: .utf8)?.contains("isRequired") == false)
        #expect(try JSONDecoder().decode(HealthOwnQuestion.self, from: plain).isRequired == false)
        var required = keloids
        required.isRequired = true
        let data = try JSONEncoder().encode(required)
        #expect(try JSONDecoder().decode(HealthOwnQuestion.self, from: data) == required)
        #expect(HealthFormTemplateRules.cleaned([required]).first?.isRequired == true)
    }

    @Test("The booking page gets required only on her questions with Required on")
    func intakeRequired() throws {
        var required = HealthOwnQuestion(key: "own.r", prompt: "Pregnant?", kind: .yesNo)
        required.isRequired = true
        let publication = HealthFormPublication(
            template: template(own: [keloids, required]), catalogs: [.en: makeHealthCatalog()], noneLabels: [:]
        )
        let questions = try #require(PublishPayloads.intake(publication, locales: [.en])).template.questions
        #expect(questions.map(\.required) == [nil, nil, true])
        let json = String(bytes: try JSONEncoder().encode(questions[1]), encoding: .utf8) ?? ""
        #expect(!json.contains("required"))
    }

    @Test("Ask details if yes (12.2, D198): stored only when on, yes or no only, kept by cleaning, sent to the page")
    func asksDetails() throws {
        let plain = try JSONEncoder().encode(keloids)
        #expect(String(bytes: plain, encoding: .utf8)?.contains("asksDetails") == false)
        let asking = HealthOwnQuestion(key: "own.d", prompt: "Keloids?", kind: .yesNo, asksDetails: true)
        #expect(try JSONDecoder().decode(HealthOwnQuestion.self, from: JSONEncoder().encode(asking)) == asking)
        #expect(HealthFormTemplateRules.cleaned([asking]).first?.asksDetails == true)
        #expect(HealthOwnQuestion(prompt: "Notes", kind: .text, asksDetails: true).asksDetails == false)

        let publication = HealthFormPublication(
            template: template(own: [keloids, asking]), catalogs: [.en: makeHealthCatalog()], noneLabels: [:]
        )
        let questions = try #require(PublishPayloads.intake(publication, locales: [.en])).template.questions
        #expect(questions.map(\.asksDetails) == [nil, nil, true])
    }

    @Test("The details the page sends come back beside their yes only, trimmed (12.2, D198)")
    func detailsDecoded() throws {
        let plaintext = Data("""
        {"schema":2,"bookingId":"bk-1","localeId":"en","formVersion":"3",\
        "answers":{"own.d":true,"own.n":false},\
        "details":{"own.d":"  Twice, on the chin ","own.n":"stale","own.x":"no answer","own.e":7},\
        "isForMinor":false,"submittedAt":"2026-10-08T14:03:21.000Z"}
        """.utf8)
        let payload = try IntakePayload.decode(plaintext)
        #expect(payload.details == ["own.d": "Twice, on the chin"])
        let without = try IntakePayload.decode(Data("""
        {"schema":2,"bookingId":"bk-1","answers":{"own.d":true},"isForMinor":false}
        """.utf8))
        #expect(without.details.isEmpty)
    }

    @Test("A client's answer to her question shows with her words")
    func answers() {
        let form = makeHealthForm(answers: ["own.k": .yes])
        let rows = HealthAnswerSummary.rows(
            form: form, template: template(own: [keloids]), catalog: makeHealthCatalog(),
            labels: .init(yes: "Yes", no: "No", none: "None", notAnswered: "-"), list: { $0.joined(separator: ", ") }
        )
        #expect(rows.contains { $0.key == "own.k" && $0.name == keloids.prompt && $0.value == "Yes" })
    }
}
