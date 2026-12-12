//
//  IPhoneCalendarViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("IPhoneCalendarViewModel")
struct IPhoneCalendarViewModelTests {
    private struct World {
        let access: FakeCalendarAccess
        let settings: FakeSettingsOpener
        let viewModel: IPhoneCalendarViewModel
        let defaults: UserDefaults
        let suite: String
    }

    private func makeWorld(access: FakeCalendarAccess) -> World {
        let suite = "iphone-calendar-vm-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let settings = FakeSettingsOpener()
        let viewModel = IPhoneCalendarViewModel(
            calendar: CalendarIntegrationService(provider: access, defaults: defaults),
            notifications: NotificationSettingsService(permissions: PermissionService(), defaults: defaults),
            settings: settings
        )
        return World(access: access, settings: settings, viewModel: viewModel, defaults: defaults, suite: suite)
    }

    @Test("Show my appointments asks the iPhone once, then remembers the choice")
    func connect() async {
        let world = makeWorld(access: FakeCalendarAccess(current: .notDetermined, answer: .full))
        defer { world.defaults.removePersistentDomain(forName: world.suite) }
        let viewModel = world.viewModel
        #expect(!viewModel.showsAppointments)

        await viewModel.setShowsAppointmentsAsync(true)

        #expect(world.access.requests == 1)
        #expect(viewModel.showsAppointments)
        #expect(viewModel.access == .on)
        #expect(world.defaults.bool(forKey: DefaultsKey.appleCalendarEnabled))

        await viewModel.setShowsAppointmentsAsync(true)
        #expect(world.access.requests == 1, "no second dialog")

        await viewModel.setShowsAppointmentsAsync(false)
        #expect(!viewModel.showsAppointments)
        #expect(!world.defaults.bool(forKey: DefaultsKey.appleCalendarEnabled))
    }

    @Test("A refusal leaves the switch off and the row points to Settings")
    func denied() async {
        let world = makeWorld(access: FakeCalendarAccess(current: .notDetermined, answer: .denied))
        defer { world.defaults.removePersistentDomain(forName: world.suite) }
        let viewModel = world.viewModel

        await viewModel.setShowsAppointmentsAsync(true)

        #expect(!viewModel.showsAppointments)
        #expect(viewModel.access == .deniedInSettings)
        viewModel.openSettings()
        #expect(world.settings.openCount == 1)
    }

    @Test("Access granted earlier but the switch off reads as off")
    func grantedButOff() {
        let world = makeWorld(access: FakeCalendarAccess(current: .full))
        defer { world.defaults.removePersistentDomain(forName: world.suite) }

        #expect(world.viewModel.access == .off)
    }

    @Test("Hide names is on by default and saves on change")
    func hideNames() {
        let world = makeWorld(access: FakeCalendarAccess(current: .full))
        defer { world.defaults.removePersistentDomain(forName: world.suite) }

        #expect(world.viewModel.hidesNames)
        world.viewModel.setHidesNames(false)
        #expect(!world.viewModel.hidesNames)
        #expect(world.defaults.object(forKey: DefaultsKey.hideNamesOnLockScreen) as? Bool == false)
    }

    @Test("The access reads on only with the switch on and the access granted")
    func access() {
        #expect(IPhoneCalendarAccess(access: .full, enabled: true) == .on)
        #expect(IPhoneCalendarAccess(access: .writeOnly, enabled: true) == .on)
        #expect(IPhoneCalendarAccess(access: .full, enabled: false) == .off)
        #expect(IPhoneCalendarAccess(access: .notDetermined, enabled: true) == .off)
        #expect(IPhoneCalendarAccess(access: .denied, enabled: true) == .deniedInSettings)
    }

    @Test("The live line quotes the event title with a sample hour in the clock of the language")
    func liveLine() {
        let line = IPhoneCalendarLiveLine.text(locale: Locale(identifier: "en_US"))
        #expect(line.contains("Bello Hub appointment"))
        #expect(line.contains("10"))
    }
}
