//
//  PermissionServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@MainActor
@Suite("PermissionService")
struct PermissionServiceTests {
    @Test("Nothing is asked until it is asked, and an answer is remembered")
    func requests() async {
        let provider = FakePermissionProvider(answers: [.notifications: .granted, .camera: .denied])
        let service = PermissionService(provider: provider)
        #expect(service.status(of: .notifications) == .notDetermined)

        let notifications = await service.request(.notifications)
        let camera = await service.request(.camera)

        #expect(notifications == .granted && camera == .denied)
        #expect(service.status(of: .notifications) == .granted)
        #expect(service.status(of: .camera) == .denied)
        #expect(service.status(of: .contacts) == .notDetermined)
        #expect(provider.requested == [.notifications, .camera])
    }

    @Test("The permissions are asked in the order of the onboarding pages, with no microphone until voice ships (D83)")
    func order() {
        #expect(PermissionKind.allCases == [.notifications, .camera, .contacts])
    }
}
