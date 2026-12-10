//
//  ImportClientsViewModelSpreadsheetTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The spreadsheet path of the import ViewModel: reading the file, mapping the columns, validating the rows.
@MainActor
@Suite("ImportClientsViewModel, spreadsheets")
struct ImportClientsViewModelSpreadsheetTests {
    private let fileURL = ImportViewModelRig.fileURL
    private let sheet = ImportViewModelRig.sheet

    @Test("A spreadsheet is read, its columns are guessed and the mapping step opens")
    func opensTheMapping() async throws {
        let rig = try ImportViewModelRig(text: sheet)

        await rig.model.openSpreadsheet(at: fileURL)

        let model = rig.model
        #expect(model.step == .mapping && model.source == .spreadsheet)
        #expect(model.fileName == "clients.csv")
        #expect(model.table?.rows.count == 4)
        #expect(model.mapping == ImportColumnMapping(name: 0, lastName: nil, phone: 1, email: nil))
        #expect(model.canContinueFromMapping)
        #expect(rig.files.readURLs == [fileURL])
    }

    @Test("Confirming the mapping validates every row: good ones are listed, bad ones say why")
    func rowsAreValidated() async throws {
        let rig = try ImportViewModelRig(text: sheet)
        await rig.model.openSpreadsheet(at: fileURL)

        await rig.model.confirmMapping()

        let model = rig.model
        #expect(model.step == .choose)
        #expect(model.readyEntries.map(\.displayName) == ["Ana", "Carla"], "a spreadsheet keeps the order of the file")
        #expect(model.skippedEntries.map(\.issue) == [.invalidPhone, .nameMissing])
        #expect(model.skippedEntries.map(\.rowNumber) == [3, 4], "row numbers are those of the file")
        #expect(model.selection.count == 2)
    }

    @Test("Rows with an extension or a damaged number stay visible, in the order of the file, and are never imported")
    func unsureNumbers() async throws {
        let rig = try ImportViewModelRig(text: [
            "Nome;Telefone", "Ana;+55 11 98765-4321", "Bia;+55 11 3123-4567 ramal 9", "Carla;5.51199E+12",
            "\"Dani\";\"+55 11 3123-4567,9\"", "Eva;+55 21 99888-7766"
        ].joined(separator: "\n"))
        await rig.model.openSpreadsheet(at: fileURL)

        await rig.model.confirmMapping()

        #expect(rig.model.readyEntries.map(\.displayName) == ["Ana", "Eva"])
        #expect(rig.model.readyEntries.compactMap(\.client?.phoneE164) == ["+5511987654321", "+5521998887766"])
        #expect(rig.model.skippedEntries.map(\.displayName) == ["Bia", "Carla", "Dani"])
        #expect(rig.model.skippedEntries.map(\.issue) == [.phoneExtraText, .phoneSpreadsheet, .phoneExtraText])
    }

    @Test("A column of damaged numbers with no title is still the phone column")
    func damagedColumnIsFound() async throws {
        let rig = try ImportViewModelRig(text: "Ana;5.51199E+12\nBia;5.51198E+12\nCarla;5.52199E+12")
        await rig.model.openSpreadsheet(at: fileURL)
        #expect(rig.model.mapping.phone == 1)

        await rig.model.confirmMapping()
        #expect(rig.model.readyEntries.isEmpty && rig.model.skippedEntries.count == 3, "no phone is lost in silence")
    }

    @Test("Changing a column changes what is imported, and a file with no name column cannot continue")
    func mappingCanBeChanged() async throws {
        let rig = try ImportViewModelRig(text: "A;B\nAna;Bia\nCarla;Dani")
        await rig.model.openSpreadsheet(at: fileURL)
        let model = rig.model

        model.setColumn(.name, to: 1)
        await model.confirmMapping()
        #expect(model.readyEntries.map(\.displayName) == ["Bia", "Dani"])

        model.back()
        model.setColumn(.name, to: nil)
        #expect(!model.canContinueFromMapping)
        await model.confirmMapping()
        #expect(model.step == .mapping, "no name column, no continue")
    }

    @Test("She can say the first row is not a header, and the columns are guessed again")
    func headerCorrection() async throws {
        let rig = try ImportViewModelRig(text: "Pessoa;Contato\nAna;(11) 98765-4321")
        await rig.model.openSpreadsheet(at: fileURL)
        #expect(rig.model.table?.hasHeader == true)

        rig.model.setFirstRowIsHeader(false)

        #expect(rig.model.table?.hasHeader == false)
        #expect(rig.model.table?.rows.count == 2)
    }

    @Test("The preview shows the first rows with the current choices")
    func preview() async throws {
        let rig = try ImportViewModelRig(text: sheet)
        await rig.model.openSpreadsheet(at: fileURL)

        #expect(rig.model.mappingPreview.map(\.displayName) == ["Ana", "Bia", ""])
        #expect(rig.model.mappingPreview.map(\.issue) == [nil, .invalidPhone, .nameMissing])

        rig.model.setColumn(.name, to: nil)
        #expect(rig.model.mappingPreview.isEmpty)
    }

    @Test("Back moves one step: choose, mapping, sources")
    func backNavigation() async throws {
        let rig = try ImportViewModelRig(text: sheet)
        await rig.model.openSpreadsheet(at: fileURL)
        await rig.model.confirmMapping()

        rig.model.back()
        #expect(rig.model.step == .mapping)
        rig.model.back()
        #expect(rig.model.step == .sources)

        let contacts = try ImportViewModelRig(contacts: [ImportViewModelRig.makeContact("Ana")])
        await contacts.model.pickContacts()
        contacts.model.back()
        #expect(contacts.model.step == .sources, "contacts have no mapping step")
    }

    // MARK: - Files that do not work

    @Test("A file that cannot be read says so and stays on the sources",
          arguments: [ImportFileError.unreadable, .tooLarge])
    func unreadableFile(error: ImportFileError) async throws {
        let rig = try ImportViewModelRig()
        rig.files.error = error

        await rig.model.openSpreadsheet(at: fileURL)

        #expect(rig.model.problem == .fileUnreadable)
        #expect(rig.model.step == .sources)
        #expect(!rig.model.isWorking)
    }

    @Test("A list still syncing with iCloud says so, as the form import does, and stays on the sources")
    func fileStillInICloud() async throws {
        let rig = try ImportViewModelRig()
        rig.files.error = CoordinatedFileError.notOnThisIPhone

        await rig.model.openSpreadsheet(at: fileURL)

        #expect(rig.model.problem == .fileInICloud(.notOnThisIPhone))
        #expect(rig.model.problem?.message.key == "formImport.error.notOnThisIPhone")
        #expect(rig.model.step == .sources)
    }

    @Test("A file with no rows says so", arguments: ["", "   \n\n", "Nome;Telefone", "Nome;Telefone\n;\n;\n"])
    func emptyFile(text: String) async throws {
        let rig = try ImportViewModelRig(text: text)

        await rig.model.openSpreadsheet(at: fileURL)

        #expect(rig.model.problem == .fileEmpty)
        #expect(rig.model.step == .sources)
    }

    // MARK: - The file importer

    @Test("Without a preset file the file importer is shown")
    func fileImporterIsShown() throws {
        let rig = try ImportViewModelRig(text: sheet)

        rig.model.chooseSpreadsheet()

        #expect(rig.model.isFileImporterPresented)
        #expect(rig.files.readURLs.isEmpty)
    }

    @Test("With a preset file (UI tests) the file importer is skipped and the file is read")
    func presetFileSkipsTheImporter() async throws {
        let preset = try #require(URL(string: "bellohub-fixture:clients.csv"))
        let rig = try ImportViewModelRig(text: sheet, presetFile: preset)

        rig.model.chooseSpreadsheet()
        await Wait.untilMain { rig.model.step == .mapping }

        #expect(!rig.model.isFileImporterPresented)
        #expect(rig.files.readURLs == [preset])
        #expect(rig.model.fileName == "clients.csv")
    }

    @Test("The file importer's answer opens the file; a cancel is not an error; a failure is")
    func fileImporterAnswers() async throws {
        let rig = try ImportViewModelRig(text: sheet)

        rig.model.fileImporterFinished(.failure(CocoaError(.userCancelled)))
        #expect(rig.model.problem == nil)

        rig.model.fileImporterFinished(.failure(CocoaError(.fileReadNoPermission)))
        #expect(rig.model.problem == .fileUnreadable)

        rig.model.fileImporterFinished(.success([fileURL]))
        await Wait.untilMain { rig.model.step == .mapping }
        #expect(rig.model.problem == nil)
    }

    // MARK: - Size

    /// What the rows cost to parse and validate is measured by `ImportColumnMapperTests`, as CPU time. A wall-clock
    /// bound here failed whenever the other suites kept the main actor busy (17 s and then 33 s on 2026-12-02), so
    /// this one only bounds what the screen itself does with the rows, on the main thread.
    @Test("2,000 rows go from file to a selectable list that is quick to read")
    func twoThousandRows() async throws {
        var lines = ["Nome;Telefone;E-mail"]
        for index in 1...2_000 {
            let digits = String(format: "%04d", index)
            lines.append("Cliente \(index);(11) 9\(digits)-\(digits);c\(index)@example.com")
        }
        let rig = try ImportViewModelRig(text: lines.joined(separator: "\r\n"))

        await rig.model.openSpreadsheet(at: fileURL)
        await rig.model.confirmMapping()
        let elapsed = CPUTime.measure {
            #expect(rig.model.readyEntries.count == 2_000)
            #expect(rig.model.selectedClients.count == 2_000)
            #expect(rig.model.skippedEntries.isEmpty)
        }

        #expect(elapsed < .seconds(1), "took \(elapsed)")
    }
}
