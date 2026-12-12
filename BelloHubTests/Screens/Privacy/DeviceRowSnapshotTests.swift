//
//  DeviceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

/// The device row of K16 (this iPhone, and one last used weeks ago) and the six digits of K4/K7 (`ApprovalNumber`,
/// also struck when expired), in every snapshot cell: no cut, split or overlapping word in any language, theme, text
/// size or width.
@MainActor
@Suite("Device row snapshots")
struct DeviceRowSnapshotTests {
    private static let weeksAgo = Date(timeIntervalSinceNow: -21 * 86_400)

    @Test("The device row and the number fit in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("DeviceRow")
            .state("this iPhone") { _ in
                DeviceRow(
                    device: AccountDevice(deviceId: "a", model: "iPhone17,2", firstSeenAt: nil, lastSeenAt: nil),
                    isThis: true
                )
            }
            .state("another device, last used weeks ago") { _ in
                DeviceRow(
                    device: AccountDevice(
                        deviceId: "b", model: "iPhone14,5", firstSeenAt: nil, lastSeenAt: Self.weeksAgo
                    ),
                    isThis: false
                )
            }
            .state("the number, and struck when expired") { _ in
                VStack(alignment: .leading) {
                    ApprovalNumber(number: "117094")
                    ApprovalNumber(number: "117094", isExpired: true)
                }
            }
            .sweep()
    }
}
