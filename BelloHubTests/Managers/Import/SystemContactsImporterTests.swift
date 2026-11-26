//
//  SystemContactsImporterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The real contact source without the system picker: a waiting `pickContacts()` always ends with what the picker
/// answered (chosen contacts, or nothing when she cancelled), and the request is withdrawn so the picker closes.
@MainActor
@Suite("SystemContactsImporter")
struct SystemContactsImporterTests {
    private func makeCandidate(_ id: String) -> ImportCandidate {
        ImportCandidate(
            id: id, name: "Ana Costa", phoneNumbers: [ImportPhoneNumber("+55 11 98123-4410", isMobile: true)]
        )
    }

    @Test("The contacts she chose reach the waiting import and the picker request ends")
    func chosenContactsArrive() async {
        let importer = SystemContactsImporter()
        let picking = Task { await importer.pickContacts() }
        #expect(await Wait.untilMain { importer.isPickerPresented })

        importer.finishPicking([makeCandidate("a"), makeCandidate("b")])

        #expect(await picking.value.map(\.id) == ["a", "b"])
        #expect(!importer.isPickerPresented)
    }

    @Test("Cancelling answers with nothing, and the picker can be opened again")
    func cancelThenPickAgain() async {
        let importer = SystemContactsImporter()
        let first = Task { await importer.pickContacts() }
        #expect(await Wait.untilMain { importer.isPickerPresented })
        importer.finishPicking(nil)
        #expect(await first.value.isEmpty)

        let second = Task { await importer.pickContacts() }
        #expect(await Wait.untilMain { importer.isPickerPresented })
        importer.finishPicking([makeCandidate("c")])
        #expect(await second.value.map(\.id) == ["c"])
    }

    @Test("A second answer from the picker is ignored")
    func secondAnswerIgnored() async {
        let importer = SystemContactsImporter()
        let picking = Task { await importer.pickContacts() }
        #expect(await Wait.untilMain { importer.isPickerPresented })
        importer.finishPicking([makeCandidate("a")])
        importer.finishPicking(nil)
        #expect(await picking.value.map(\.id) == ["a"])
    }

    @Test("A second request while the picker is open answers at once with nothing")
    func secondRequestWhileOpen() async {
        let importer = SystemContactsImporter()
        let first = Task { await importer.pickContacts() }
        #expect(await Wait.untilMain { importer.isPickerPresented })
        #expect(await importer.pickContacts().isEmpty)
        importer.finishPicking([makeCandidate("a")])
        #expect(await first.value.map(\.id) == ["a"])
    }
}
