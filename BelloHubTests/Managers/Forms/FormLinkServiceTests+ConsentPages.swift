//
//  FormLinkServiceTests+ConsentPages.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D229: a consent that is her document sends its pages before its link, each once.
extension FormLinkServiceTests {
    private func documentConsent(pages: [ConsentPageImage]) -> CustomForm {
        var form = makeConsentForm()
        form.usedAt = nil
        form.consent = FormConsentText(
            text: "", attachment: ConsentAttachment(fileName: "termo.pdf", pages: pages.map {
                ConsentAttachmentPage(sha256: $0.sha256, width: 1131, height: 1600, byteCount: $0.data.count)
            }), asksInitials: true
        )
        return form
    }

    @Test("The pages go up first, asked for then sent; a second link sends none again")
    func sendsPagesOnce() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let pages = (0..<5).map { ConsentPageImage(data: Data([0xFF, 0xD8, UInt8($0), 0xFF, 0xD9])) }
        let form = documentConsent(pages: pages)
        rig.forms.stored = [form]
        for page in pages { rig.forms.pages[page.sha256] = page }
        let target = FormLinkTarget.custom(formID: form.formID, version: form.version)

        _ = try await rig.service.create(for: client, target: target)
        let calls = await rig.inbox.pageCalls
        #expect(calls.first?.allSatisfy { $0.data == nil } == true && calls.first?.count == 5)
        #expect(calls.dropFirst().map(\.count) == [4, 1], "at most four pages with data in one call")
        #expect(await rig.inbox.storedPages.count == 5)

        _ = try await rig.service.create(for: makeID(501), target: target)
        let again = await rig.inbox.pageCalls.dropFirst(calls.count)
        #expect(again.count == 1 && again.first?.allSatisfy { $0.data == nil } == true)
        #expect(await rig.inbox.writes.filter { $0.hasPrefix("createFormLink") }.count == 2)
    }

    @Test("A page this iPhone does not have yet stops the link before it is made")
    func missingPage() async throws {
        let rig = try await makeRig()
        defer { UserDefaults.standard.removePersistentDomain(forName: rig.suite) }
        let form = documentConsent(pages: [ConsentPageImage(data: Data([0xFF, 0xD8, 0x01, 0xFF, 0xD9]))])
        rig.forms.stored = [form]
        await #expect(throws: FormLinkError.formUnavailable) {
            try await rig.service.create(for: client, target: .custom(formID: form.formID, version: form.version))
        }
        #expect(await rig.inbox.writes.filter { $0.hasPrefix("createFormLink") }.isEmpty)
    }
}
