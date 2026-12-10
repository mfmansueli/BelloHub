//
//  FormSendViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Sending a form: who and what stay chosen through every failure, and the status never says more than it knows.
@MainActor
@Suite("FormSendViewModel")
struct FormSendViewModelTests {
    private struct Rig {
        let links: FormLinkService
        let inbox: FakeInboxRepository
        let vault: VaultService
        let forms: FakeFormVersions
        let clipboard: FakeClipboard
        let queue: OutboundQueue
        let suite: String
        let ana: Client

        func clean() { UserDefaults.standard.removePersistentDomain(forName: suite) }
    }

    private func makeRig(hasPro: Bool = true) async throws -> Rig {
        let inbox = FakeInboxRepository()
        await inbox.setFormLinkNow(formsNow)
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let ana = makeClient(id: makeID(500), name: "Ana")
        _ = try await #require(vault.repository).save(ana)
        let suite = "test.formSend.\(UUID().uuidString)"
        let queue = OutboundQueue(
            repository: inbox, defaults: UserDefaults(suiteName: suite) ?? .standard, now: { formsNow },
            retryDelays: [.seconds(600)], sleeper: { try await Task.sleep(for: $0) }
        )
        queue.start(userID: "pro-1")
        let forms = FakeFormVersions(hasPro: hasPro)
        let links = FormLinkService(vault: vault, inbox: inbox, queue: queue, now: { formsNow })
        links.forms = forms
        return Rig(
            links: links, inbox: inbox, vault: vault, forms: forms, clipboard: FakeClipboard(), queue: queue,
            suite: suite, ana: ana
        )
    }

    private func makeViewModel(_ rig: Rig, clientID: UUID? = nil, linkID: UUID? = nil, formID: UUID? = nil)
        -> FormSendViewModel {
        FormSendViewModel(
            clientID: clientID, linkID: linkID, formID: formID, links: rig.links, vault: rig.vault, forms: rig.forms,
            locale: Locale(identifier: "en"), clipboard: rig.clipboard, now: { formsNow }
        )
    }

    @Test("From a form: she picks the client, the form stays chosen, and only it shows until she asks")
    func fromForm() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, formID: makeID(1))
        await viewModel.loadAsync()
        #expect(viewModel.phase == .choosingClient && !viewModel.canCreateLink)
        viewModel.pick(rig.ana)
        #expect(viewModel.phase == .choosing && viewModel.selected?.title == "Skin follow-up")
        #expect(viewModel.visibleChoices.count == 1 && viewModel.canCreateLink)
        viewModel.showAllForms()
        #expect(viewModel.visibleChoices.count == viewModel.choices.count)
    }

    @Test("From a client: the link is made, shown with its address, and nothing says it was sent")
    func fromClient() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id, formID: makeID(1))
        await viewModel.loadAsync()
        #expect(try #require(viewModel.messageSentence).contains("Ana") && viewModel.message == nil)
        await viewModel.createLinkAsync()
        #expect(viewModel.linkState == .created && viewModel.address != nil && !viewModel.reusedOpenLink)
        #expect(viewModel.steps.map(\.kind) == [.created, .notSent, .waiting])
        #expect(viewModel.sender.shareText != nil, "no number: the share sheet opens in the same touch")
        viewModel.sender.shareFinished(nil)
        #expect(viewModel.linkState == .created, "closing the share sheet sends nothing")
        viewModel.copy()
        let address = try #require(viewModel.address?.url.absoluteString)
        let message = try #require(viewModel.message)
        #expect(message.sentence.contains("Ana") && message.sentence.contains("Skin follow-up"))
        #expect(rig.clipboard.written == ["\(message.sentence)\n\(address)"], "the link never goes alone")
        #expect(await Wait.untilMain { viewModel.linkState == .copied })
    }

    @Test("A link already open is shown as it is, never a second one")
    func alreadyOpen() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let made = try await rig.links.create(for: rig.ana.id, target: .custom(formID: makeID(1), version: 1))
        let viewModel = makeViewModel(rig, formID: makeID(1))
        await viewModel.loadAsync()
        #expect(viewModel.hasOpenLink(rig.ana.id))
        viewModel.pick(rig.ana)
        #expect(viewModel.link?.id == made.id && viewModel.reusedOpenLink)
        viewModel.chooseAnother()
        await viewModel.createLinkAsync()
        #expect(viewModel.reusedOpenLink && viewModel.sender.shareText == nil, "never the same message twice by itself")
        // Its address is asked for again (the same id), so the writes are counted by what they ask for.
        #expect(Set(await rig.inbox.writes.filter { $0.hasPrefix("createFormLink") }).count == 1)
    }

    @Test("Without connection nothing is made, the client and the form stay chosen, and trying again makes one link")
    func offline() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        await rig.inbox.setWriteFailure(.unreachable)
        let viewModel = makeViewModel(rig, clientID: rig.ana.id, formID: makeID(1))
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        #expect(viewModel.problem == .offline && viewModel.phase == .choosing)
        #expect(viewModel.selected?.title == "Skin follow-up" && viewModel.client?.id == rig.ana.id)
        #expect(viewModel.canCreateLink && rig.links.links.isEmpty)
        await rig.inbox.setWriteFailure(nil)
        await viewModel.createLinkAsync()
        #expect(viewModel.problem == nil && viewModel.linkState == .created)
        #expect(Set(await rig.inbox.publishedForms.keys).count == 1)
    }

    @Test("Without Pro her own form opens the plan, and the form stays where it was")
    func withoutPro() async throws {
        let rig = try await makeRig(hasPro: false)
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id)
        await viewModel.loadAsync()
        viewModel.select(try #require(viewModel.choices.first { $0.title != nil }))
        #expect(viewModel.showsPro)
        #expect(await rig.inbox.writes.isEmpty)
    }

    @Test("When Pro comes back, the form she had tapped is ticked, with the whole list; without it nothing moves")
    func proBack() async throws {
        let rig = try await makeRig(hasPro: false)
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id)
        await viewModel.loadAsync()
        #expect(viewModel.isBatch, "the record's own Send ticks several (F8a)")
        let wanted = try #require(viewModel.choices.last { $0.needsPro })
        viewModel.toggle(wanted)
        #expect(viewModel.showsPro && !viewModel.ticked.contains(wanted.id))
        await viewModel.accessChangedAsync()
        #expect(!viewModel.ticked.contains(wanted.id), "still without Pro")
        viewModel.toggle(wanted)
        rig.forms.currentAccess = FormsAccess(hasPro: true)
        await viewModel.accessChangedAsync()
        #expect(viewModel.ticked.contains(wanted.id) && viewModel.showsEveryChoice)
    }

    @Test("While a link is being made the client and the form cannot change: it is never shown for another client")
    func recipientStaysWhileMaking() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let bia = makeClient(id: makeID(501), name: "Bia")
        _ = try await rig.vault.repository?.save(bia)
        let gate = Gate()
        await rig.inbox.holdFormLinks(at: gate)
        let viewModel = makeViewModel(rig, clientID: rig.ana.id, formID: makeID(1))
        await viewModel.loadAsync()
        let making = Task { await viewModel.createLinkAsync() }
        #expect(await Wait.untilMain { gate.hasWaiter })
        viewModel.changeClient()
        viewModel.pick(bia)
        gate.open()
        await making.value
        #expect(viewModel.client?.id == rig.ana.id && viewModel.link?.clientID == rig.ana.id)
        #expect(viewModel.linkState == .created && viewModel.address != nil)
    }

    @Test("An address that comes after she went on to another link is not shown for that one")
    func lateAddress() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let skin = FormLinkTarget.custom(formID: makeID(1), version: 1)
        let anas = try await rig.links.create(for: rig.ana.id, target: skin)
        let bia = makeClient(id: makeID(501), name: "Bia")
        _ = try await rig.vault.repository?.save(bia)
        let bias = try await rig.links.create(for: bia.id, target: skin)
        let gate = Gate()
        await rig.inbox.holdFormLinks(at: gate)
        let viewModel = makeViewModel(rig, formID: makeID(1))
        await viewModel.loadAsync()
        viewModel.pick(rig.ana)
        #expect(viewModel.link?.id == anas.id)
        #expect(await Wait.untilMain { gate.hasWaiter })
        viewModel.chooseAnother()
        viewModel.pick(bia)
        #expect(viewModel.link?.id == bias.id && viewModel.address == nil)
        gate.open()
        let expected = try await rig.links.address(of: bias)
        #expect(await Wait.untilMain { !viewModel.isLoadingAddress && viewModel.address != nil })
        #expect(viewModel.address == expected)
    }

    @Test("A client deleted meanwhile says so instead of an empty screen")
    func missing() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: makeID(999))
        await viewModel.loadAsync()
        #expect(viewModel.phase == .missing)
    }

    @Test("Turning a link off offline says it is ending, not ended")
    func cancelOffline() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id, formID: makeID(1))
        await viewModel.loadAsync()
        await viewModel.createLinkAsync()
        await rig.inbox.setWriteFailure(.unreachable)
        await viewModel.cancelLinkAsync()
        #expect(viewModel.linkState == .ending && viewModel.address == nil)
        #expect(viewModel.steps.map(\.kind) == [.cancelRequested, .waitingToEnd])
    }

    @Test("Only a long list of forms has a search; it keeps the chosen form in sight")
    func search() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let few = makeViewModel(rig, clientID: rig.ana.id)
        await few.loadAsync()
        #expect(!few.showsSearch)

        rig.forms.stored += (10..<20).map {
            CustomForm(formID: makeID($0), title: "Extra \($0)", questions: [makeQuestion(10)], createdAt: formsNow)
        }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id)
        await viewModel.loadAsync()
        viewModel.select(try #require(viewModel.choices.first { $0.title == "Skin follow-up" }))
        #expect(viewModel.showsSearch && viewModel.visibleChoices.count == viewModel.choices.count)
        viewModel.query = " extra 12 "
        #expect(Set(viewModel.visibleChoices.compactMap(\.title)) == ["Skin follow-up", "Extra 12"])
        #expect(!viewModel.hasNoMatch)
        viewModel.query = "zzz"
        #expect(viewModel.hasNoMatch && viewModel.visibleChoices.map(\.title) == ["Skin follow-up"])
        viewModel.query = "  "
        #expect(!viewModel.hasNoMatch && viewModel.visibleChoices.count == viewModel.choices.count)
    }

    @Test("A share that cannot be kept is said: the steps would go on saying it was not sent")
    func shareNotKept() async throws {
        let store = try await ReadOnlyVault.make { [link = makeFormLink(clientID: makeID(500))] repository in
            try await repository.save(makeClient(id: makeID(500), name: "Ana"))
            try await repository.save(link)
        }
        defer { store.remove() }
        let inbox = FakeInboxRepository()
        let vault = VaultService(repository: store.repository)
        let links = FormLinkService(vault: vault, inbox: inbox, queue: nil, now: { formsNow })
        let forms = FakeFormVersions()
        links.forms = forms
        await links.load()
        let link = try #require(links.links.first)
        let viewModel = FormSendViewModel(
            clientID: nil, linkID: link.id, formID: nil, links: links, vault: vault, forms: forms,
            locale: Locale(identifier: "en"), clipboard: FakeClipboard(), now: { formsNow }
        )
        await viewModel.loadAsync()
        #expect(viewModel.link?.id == link.id)
        await viewModel.recordShare(of: link, via: .copy)
        #expect(viewModel.errorMessage == String(interface: LocalizedStringResource("formLink.error.shareNotKept")))
        #expect(viewModel.linkState == .created)
    }

    @Test("A form made from here comes back first and chosen, for the same client")
    func created() async throws {
        let rig = try await makeRig()
        defer { rig.clean() }
        let viewModel = makeViewModel(rig, clientID: rig.ana.id)
        await viewModel.loadAsync()
        let form = CustomForm(formID: makeID(9), title: "Just made", questions: [makeQuestion(10)], createdAt: formsNow)
        rig.forms.stored.append(form)
        await viewModel.formCreatedAsync(form)
        #expect(viewModel.choices.first?.isNew == true && viewModel.selected?.title == "Just made")
        #expect(viewModel.client?.id == rig.ana.id)
    }
}
