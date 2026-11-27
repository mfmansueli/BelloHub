//
//  ToastServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("ToastService")
struct ToastServiceTests {
    private struct Harness {
        let service: ToastService
        let scheduler: ManualToastScheduler
        let announcer: RecordingAnnouncer
    }

    private func makeHarness(context: ToastTiming.Context = ToastTiming.Context()) -> Harness {
        let scheduler = ManualToastScheduler()
        let announcer = RecordingAnnouncer()
        let service = ToastService(
            scheduler: scheduler, announcer: { announcer.announce($0) }, context: { context }
        )
        return Harness(service: service, scheduler: scheduler, announcer: announcer)
    }

    /// A root host and, over it, a sheet's host.
    private func makeSheetHosts(on service: ToastService) -> (root: UUID, sheet: UUID) {
        let root = UUID()
        let sheet = UUID()
        service.hostAppeared(root)
        service.hostAppeared(sheet, isPresentation: true)
        return (root, sheet)
    }

    private func undo(_ ran: @escaping @MainActor () -> Void = {}) -> ToastAction {
        ToastAction(.undo, perform: ran)
    }

    // MARK: - Showing

    @Test("A toast shows, is said to VoiceOver, plays the success haptic and leaves after 3 s")
    func showsAnnouncesAndLeaves() {
        let harness = makeHarness()
        harness.service.show("Archived")

        #expect(harness.service.current?.message == "Archived")
        #expect(harness.service.current?.kind == .done)
        #expect(harness.announcer.lines == ["Archived"])
        #expect(harness.service.hapticCue?.haptic == .success)
        #expect(harness.scheduler.pendingDelays == [ToastTiming.plain])

        harness.scheduler.fireAll()
        #expect(harness.service.current == nil)
    }

    @Test("The announcement of a toast with a button says the words, then the button")
    func announcementNamesTheButton() {
        let harness = makeHarness()
        harness.service.show("Archived", action: undo())

        #expect(harness.announcer.lines == ["Archived, \(ToastAction.Title.undo.text())"])
        #expect(harness.scheduler.pendingDelays == [ToastTiming.withAction])
    }

    @Test("A failure plays the error haptic, a partial result the warning")
    func problemHaptics() {
        let harness = makeHarness()
        harness.service.show("Couldn't save that change", kind: .problem)
        #expect(harness.service.hapticCue?.haptic == .error)

        harness.service.show("2 of 3 sent", kind: .problem, feedback: .needsAttention)
        #expect(harness.service.hapticCue?.haptic == .warning)
    }

    @Test("The same words again only restart the time: no new pill, no second haptic or announcement")
    func sameMessageRestarts() throws {
        let harness = makeHarness()
        harness.service.show("Saved")
        let first = try #require(harness.service.current)
        let cue = harness.service.hapticCue

        harness.service.show("Saved")

        #expect(harness.service.current?.id == first.id)
        #expect(harness.service.hapticCue == cue)
        #expect(harness.announcer.lines == ["Saved"])
        #expect(harness.scheduler.pendingDelays == [ToastTiming.plain])
    }

    @Test("A new toast takes the place of the one up, and the old button goes with it")
    func newToastReplaces() {
        let harness = makeHarness()
        var undone = false
        harness.service.show("Archived", action: undo { undone = true })
        harness.service.show("Service deleted")

        #expect(harness.service.current?.message == "Service deleted")
        harness.service.performAction()
        #expect(!undone)
    }

    @Test("Its button runs once and dismisses it")
    func buttonRunsAndDismisses() {
        let harness = makeHarness()
        var runs = 0
        harness.service.show("Archived", action: undo { runs += 1 })

        harness.service.performAction()
        harness.service.performAction()

        #expect(runs == 1)
        #expect(harness.service.current == nil)
        #expect(harness.scheduler.pending.isEmpty)
    }

    // MARK: - On return

    @Test("showOnReturn waits until the sheet in front closes, then shows on the screen beneath")
    func onReturnWaitsForTheSheet() {
        let harness = makeHarness()
        let hosts = makeSheetHosts(on: harness.service)

        harness.service.showOnReturn("Service deleted")
        #expect(harness.service.current == nil)
        #expect(harness.announcer.lines.isEmpty)

        harness.service.hostDisappeared(hosts.sheet)
        #expect(harness.service.current?.message == "Service deleted")
        #expect(harness.service.topHost == hosts.root)
        #expect(harness.announcer.lines == ["Service deleted"])
    }

    @Test("showOnReturn gives up waiting after 1 s and shows where it is")
    func onReturnGivesUp() {
        let harness = makeHarness()
        _ = makeSheetHosts(on: harness.service)

        harness.service.showOnReturn("Service deleted")
        #expect(harness.scheduler.pendingDelays == [ToastTiming.onReturnGiveUp])

        harness.scheduler.fire(after: ToastTiming.onReturnGiveUp)
        #expect(harness.service.current?.message == "Service deleted")
    }

    @Test("showOnReturn with no sheet in front shows at once")
    func onReturnWithoutSheet() {
        let harness = makeHarness()
        harness.service.hostAppeared(UUID())

        harness.service.showOnReturn("Saved")
        #expect(harness.service.current?.message == "Saved")
    }

    // MARK: - Results and work

    @Test("A result waits behind a toast with a button, and only the newest result is kept")
    func resultWaitsBehindAButton() {
        let harness = makeHarness()
        harness.service.show("Archived", action: undo())
        harness.service.showResult("Export ready")
        harness.service.showResult("3 clients imported")
        #expect(harness.service.current?.message == "Archived")

        harness.service.dismiss()
        #expect(harness.service.current?.message == "3 clients imported")
        harness.service.dismiss()
        #expect(harness.service.current == nil)
    }

    @Test("A result shows at once when nothing with a button is up")
    func resultShowsAtOnce() {
        let harness = makeHarness()
        harness.service.show("Saved")
        harness.service.showResult("Export ready")
        #expect(harness.service.current?.message == "Export ready")
    }

    @Test("Work ends in the same pill, with the result's haptic")
    func workEndsInTheSamePill() {
        let harness = makeHarness()
        let work = harness.service.showWorking("Preparing your export…")
        #expect(harness.service.current?.kind == .working)
        #expect(harness.service.hapticCue == nil)
        #expect(harness.scheduler.pendingDelays == [ToastTiming.workingCap])

        harness.service.finish(work, with: "Export ready")

        #expect(harness.service.current?.id == work)
        #expect(harness.service.current?.kind == .done)
        #expect(harness.service.hapticCue?.haptic == .success)
        #expect(harness.scheduler.pendingDelays == [ToastTiming.plain])
    }

    @Test("An older work never ends a newer one; its result waits its turn")
    func olderWorkNeverEndsANewer() {
        let harness = makeHarness()
        let older = harness.service.showWorking("Preparing your export…")
        let newer = harness.service.showWorking("Importing…")

        harness.service.finish(older, with: "Export ready")
        #expect(harness.service.current?.id == newer)
        #expect(harness.service.current?.kind == .working)

        harness.service.endWorking(older)
        #expect(harness.service.current?.id == newer)

        harness.service.finish(newer, with: "3 clients imported")
        #expect(harness.service.current?.message == "3 clients imported")
        harness.service.dismiss()
        #expect(harness.service.current?.message == "Export ready")
    }

    @Test("endWorking lets its own pill go")
    func endWorkingDismisses() {
        let harness = makeHarness()
        let work = harness.service.showWorking("Publishing…")
        harness.service.endWorking(work)
        #expect(harness.service.current == nil)
    }

    // MARK: - Clearing and hosts

    @Test("clear drops the toast, the waiting result, the pending return and every button closure")
    func clearDropsEverything() {
        let harness = makeHarness()
        let hosts = makeSheetHosts(on: harness.service)
        var undone = false
        harness.service.show("Archived", action: undo { undone = true })
        harness.service.showResult("Export ready")
        harness.service.showOnReturn("Service deleted")

        harness.service.clear()
        harness.service.performAction()
        harness.service.hostDisappeared(hosts.sheet)
        harness.scheduler.fireAll()

        #expect(harness.service.current == nil)
        #expect(!undone)
    }

    @Test("Only the topmost host on screen draws the pill")
    func topmostHostOnly() {
        let harness = makeHarness()
        let hosts = makeSheetHosts(on: harness.service)
        #expect(harness.service.topHost == hosts.sheet)

        harness.service.hostDisappeared(hosts.sheet)
        #expect(harness.service.topHost == hosts.root)

        harness.service.hostAppeared(hosts.sheet, isPresentation: true)
        harness.service.hostAppeared(hosts.root)
        #expect(harness.service.topHost == hosts.root)
    }

    // MARK: - Assistive technologies

    @Test("With VoiceOver a toast with a button stays 12 s, and its time stops while focus is on it")
    func voiceOverFocusStopsTheTime() {
        let harness = makeHarness(context: ToastTiming.Context(voiceOverRunning: true))
        harness.service.show("Archived", action: undo())
        #expect(harness.scheduler.pendingDelays == [ToastTiming.voiceOverWithAction])

        harness.service.accessibilityFocusChanged(isFocused: true)
        #expect(harness.scheduler.pending.isEmpty)

        harness.service.accessibilityFocusChanged(isFocused: false)
        #expect(harness.scheduler.pendingDelays == [ToastTiming.voiceOverWithAction])
    }

    @Test("With Switch Control a toast with a button stays until she dismisses it")
    func switchControlKeepsAnActionableToast() {
        let harness = makeHarness(context: ToastTiming.Context(switchControlRunning: true))
        harness.service.show("Archived", action: undo())
        #expect(harness.scheduler.pending.isEmpty)

        harness.service.show("Saved")
        #expect(harness.scheduler.pendingDelays == [ToastTiming.plain])
    }

    @Test("-uiToastHold keeps every toast 60 s")
    func holdForUITests() {
        let harness = makeHarness(context: ToastTiming.Context(holdsForUITests: true))
        harness.service.show("Saved")
        #expect(harness.scheduler.pendingDelays == [ToastTiming.uiTestHold])
    }

    @Test("announce speaks without a pill; with haptic it plays the success haptic")
    func announceOnly() {
        let harness = makeHarness()
        harness.service.announce("Copied")
        #expect(harness.service.current == nil)
        #expect(harness.service.hapticCue == nil)

        harness.service.announce("Copied", haptic: true)
        #expect(harness.announcer.lines == ["Copied", "Copied"])
        #expect(harness.service.hapticCue?.haptic == .success)
    }
}
