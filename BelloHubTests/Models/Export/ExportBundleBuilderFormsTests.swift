//
//  ExportBundleBuilderFormsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// M2: her forms, drafts, links and answers in Export all.
@Suite("ExportBundleBuilder, her forms")
struct ExportBundleBuilderFormsTests {
    private let builder = ExportBundleBuilder(
        formatters: Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "America/Sao_Paulo") ?? .current,
            currencyCode: "BRL"
        ),
        locale: Locale(identifier: "en"), now: formsNow
    )
    private let ana = makeClient(id: makeID(500), name: "Ana Costa")

    private func makeSnapshot() -> ExportSnapshot {
        var snapshot = ExportSnapshot()
        snapshot.clients = [ana]
        snapshot.customForms = [makeSkinForm()]
        return snapshot
    }

    @Test("Every version and every draft is listed with its title, version and whether the form is archived")
    func forms() {
        var snapshot = makeSnapshot()
        snapshot.customForms = [
            makeSkinForm(), CustomFormRules.archived(makeSkinFormV2(), at: formsNow),
            CustomForm(formID: makeID(9), title: "Brows", createdAt: formsNow)
        ]
        snapshot.formDrafts = [CustomFormDraft(
            form: CustomForm(formID: makeID(8), title: " ", createdAt: formsNow), baseVersion: nil,
            updatedAt: formsNow
        )]

        let table = builder.formsTable(snapshot)

        #expect(table.header == ["Form", "Version", "Draft", "Description", "Add up points", "Archived", "Date"])
        let rows = Set(table.rows.map { Array($0.prefix(6)) })
        #expect(rows == [
            ["Skin follow-up", "1", "No", "About two minutes.", "Yes", "Yes"],
            ["Skin follow-up", "2", "No", "About two minutes.", "Yes", "Yes"],
            ["Brows", "1", "No", "", "No", "No"],
            ["Untitled form", "1", "Yes", "", "No", "No"]
        ])
    }

    @Test("Each question carries its options with their points; yes and no are words, and a text question is one row")
    func questions() {
        let rows = builder.formQuestionsTable(makeSnapshot()).rows

        #expect(rows.count == 11, "3 + 4 + 2 options and two questions without any")
        #expect(rows[1].suffix(2) == ["A bit tight", "Total: 1"])
        #expect(rows[0].suffix(2) == ["Comfortable", ""], "no points is empty, not 0")
        #expect(rows[7].suffix(2) == ["Yes", "Total: 3"] && rows[8].suffix(2) == ["No", ""])
        #expect(rows[9].suffix(3) == ["No", "", ""], "a text question, not required")
    }

    @Test("Each range of each indicator is there, with her name for it")
    func ranges() {
        let table = builder.formRangesTable(makeSnapshot())

        #expect(table.rows.map { $0[3] } == ["Total", "Total", "Total"])
        #expect(table.rows.map { $0[5] } == ["R1", "R2", "R3"])
        #expect(table.rows.allSatisfy { !$0[4].isEmpty })
    }

    @Test("A draft is copied with the question and the indicator she left half written")
    func draftAsWritten() {
        var question = makeQuestion(10, text: "Changed while writing")
        question.options = [makeOption(11, "Half an answer")]
        let added = FormIndicator(id: hydrationID, name: "Hydration", ranges: makeRanges([0]))
        var snapshot = makeSnapshot()
        snapshot.customForms = []
        snapshot.formDrafts = [CustomFormDraft(
            form: makeSkinForm(), baseVersion: nil, openQuestion: .init(question: question, number: 1),
            openIndicator: .init(indicator: added, isNew: true), updatedAt: formsNow
        )]

        #expect(builder.formQuestionsTable(snapshot).rows[0][3] == "Changed while writing")
        #expect(builder.formQuestionsTable(snapshot).rows[0].contains("Half an answer"))
        #expect(builder.formRangesTable(snapshot).rows.last?[3] == "Hydration")
    }

    @Test("A link says who, which form, where it stands and when, and no file carries its address, token or id")
    func links() throws {
        var snapshot = makeSnapshot()
        let shared = FormLinkRules.shared(
            makeFormLink(createdAt: formsNow.addingTimeInterval(-60)), via: .whatsApp, now: formsNow
        )
        let health = makeFormLink(target: .health(version: 1), createdAt: formsNow)
        var unconfirmed = makeFormLink(createdAt: formsNow)
        unconfirmed.pendingSince = formsNow
        snapshot.formLinks = [health, unconfirmed, shared]
        snapshot.formResponses = [makeAnswer(reviewedAnswers)]

        let rows = builder.formLinksTable(snapshot).rows

        #expect(rows.map { Array($0.prefix(4)) } == [
            ["Ana Costa", "Skin follow-up", "1", "Link shared"], ["Ana Costa", "Health form", "1", "Link created"]
        ])
        #expect(!rows[0][4].isEmpty && !rows[0][5].isEmpty && !rows[0][6].isEmpty && rows[0][7].isEmpty)
        for entry in builder.formEntries(snapshot) {
            let text = try #require(String(bytes: entry.data, encoding: .utf8)).lowercased()
            #expect(!text.contains("http") && !text.contains("/f/"), "\(entry.name)")
            for link in snapshot.formLinks { #expect(!text.contains(link.wireID), "\(entry.name)") }
        }
    }

    @Test("Every answer is written with its question, a blank one says so, and her result and note have their own file")
    func answers() {
        var answer = makeAnswer(reviewedAnswers, reviewedAt: formsNow)
        answer.note = "Uses sunscreen only in summer"
        var snapshot = makeSnapshot()
        snapshot.formResponses = [answer]

        let rows = builder.formAnswersTable(snapshot).rows
        #expect(rows.count == 5, "one per question, answered or not")
        #expect(rows[0][0] == "Ana Costa" && rows[0][1] == "Skin follow-up" && rows[0][2] == "1")
        #expect(rows.map { $0[5] } == ["Tight and flaky", "Forehead, Cheeks", "Yes", "No answer", "No answer"])

        let results = builder.formResultsTable(snapshot).rows
        #expect(results.count == 1)
        #expect(results[0][4] == "Total: 7 of 8 points, R2")
        #expect(results[0][5] == "Uses sunscreen only in summer" && !results[0][6].isEmpty)
    }

    @Test("An answer whose version is not on this iPhone is still written, with the questions another version has")
    func answerOfAMissingVersion() {
        var snapshot = makeSnapshot()
        snapshot.formResponses = [makeAnswer(
            makeAnswers([(10, choices(13)), (77, .text("Typed by the client"))]), version: 9
        )]

        let rows = builder.formAnswersTable(snapshot).rows
        #expect(rows.map { $0[5] } == ["Tight and flaky", "Typed by the client"])
        #expect(rows.allSatisfy { $0[1] == "Skin follow-up" && $0[2] == "9" })
        #expect(builder.formResultsTable(snapshot).rows[0][4].isEmpty, "no result without that version's rules")
    }

    @Test("The column names exist in every language of the app", arguments: ["pt-BR", "ar", "hi", "de"])
    func localizedHeaders(language: String) {
        let locale = Locale(identifier: language)
        let localized = ExportBundleBuilder(
            formatters: Formatters(locale: locale, timeZone: .gmt, currencyCode: "BRL"), locale: locale, now: formsNow
        )
        let snapshot = makeSnapshot()
        for table in [localized.formsTable(snapshot), localized.formLinksTable(snapshot)] {
            #expect(table.header.allSatisfy { !$0.isEmpty && !$0.contains("export.csv") && !$0.contains("form") })
        }
    }
}
