//
//  PrototypeShotsUITests+Devices.swift
//  BelloHubUITests
//

import XCTest

/// Devices and keys (multi-device step 6, canvas `aparelhos-chaves-2026-12`): one picture per board the app draws,
/// named after its board (K4 to K22), seeded by `-uiDevices` and `-uiRecoveryKey`, for the capture pass against the
/// canvas. The same routes as `DevicesAuditUITests`, but soft.
extension PrototypeShotsUITests {
    func testDevicesBoards() {
        walkDeviceList()
        walkSpareKeyOffer()
        walkApproval()
        walkWithoutKey()
        finish("devices")
    }

    /// K15 Privacy with its devices row, K16 the list, K17 one device, K18 the question before removing it.
    private func walkDeviceList() {
        walk(Self.more + ["-uiDevices", "devices"]) { screen in
            screen.settings("more.privacyRow")
            screen.shot("K15", bringing: "privacy.devicesRow")
            screen.tap("privacy.devicesRow")
            screen.shot("K16", Self.oldDevice)
            screen.tap(Self.oldDevice)
            screen.shot("K17", "deviceDetail.removeButton")
            screen.tap("deviceDetail.removeButton")
            screen.shot("K18", "deviceDetail.confirmRemoveButton")
        }
    }

    /// K11 the spare key offer from Privacy, K13 once it is saved.
    private func walkSpareKeyOffer() {
        walk(Self.more + ["-uiDevices", "devices"]) { screen in
            screen.settings("more.privacyRow")
            screen.tap("privacy.recoveryKeyRow")
            screen.shot("K11", "recoveryKey.saveButton")
            screen.tap("recoveryKey.saveButton")
            screen.shot("K13", "recoveryKey.saved.title")
        }
    }

    /// K7 to K10 on the iPhone that approves: the request, its number, approved; then It's not me.
    private func walkApproval() {
        walk(Self.more + ["-uiDevices", "approver"]) { screen in
            screen.shot("K7", "deviceApproval.showNumberButton", timeout: 20)
            screen.tap("deviceApproval.showNumberButton")
            screen.shot("K8", "approval.number", timeout: 15)
            screen.tap("deviceApproval.approveButton")
            screen.shot("K9", "deviceApproval.approved")
        }
        walk(Self.more + ["-uiDevices", "approver"]) { screen in
            screen.tap("deviceApproval.showNumberButton", timeout: 20)
            _ = screen.waits("approval.number", timeout: 15)
            screen.tap("deviceApproval.notMeButton")
            screen.shot("K10", "deviceApproval.refused")
        }
    }

    /// K4 with its number, K20 once it expired, K14 the spare key entry, K22 no other device and its new-key question,
    /// K21 after a refused request.
    private func walkWithoutKey() {
        walk(Self.more + ["-uiDevices", "newDevice"]) { screen in
            screen.shot("K4", "approval.number", timeout: 20)
        }
        walk(Self.more + ["-uiDevices", "newDeviceExpired"]) { screen in
            screen.shot("K20", "deviceAccess.newNumberButton", timeout: 30)
            screen.tap("deviceAccess.recoveryKeyButton")
            screen.shot("K14", "recoveryKey.field")
            screen.tap("recoveryKey.cancelButton")
            screen.tap("deviceAccess.noOtherDeviceButton")
            screen.shot("K22", "noKey.title")
            screen.tap("noKey.newKeyButton")
            screen.shot("K22-confirm", "noKey.confirmButton")
        }
        walk(Self.more + ["-uiDevices", "newDeviceRefused"]) { screen in
            screen.shot("K21", "removedHere.title", timeout: 30)
        }
    }

    private static let oldDevice = "devices.row.00000000-0000-4000-8000-0000000000b3"
}
