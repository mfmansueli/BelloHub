//
//  ICloudFullLine.swift
//  BelloHub
//

import SwiftUI

/// The iCloud-full line inside her profile card, in Quick access and on More (D102, HOME-2): the cloud, "iCloud is
/// full: new changes stay on this iPhone" and a chevron to Privacy and security, whose "In your iCloud" row says what
/// to do.
/// Shows only while `ICloudSyncLines.showsFullNotice` says so; nothing otherwise, and nothing without the sync
/// service (previews). Home itself shows only the badge on her avatar.
struct ICloudFullLine: View {
    let identifier: String
    let onOpen: () -> Void

    @Environment(SyncStatusService.self) private var iCloud: SyncStatusService?

    var body: some View {
        if let status = iCloud?.status, ICloudSyncLines.showsFullNotice(status) {
            // Notice level 2 (D126): one line with a dot and "View", the whole row the button; no amber box.
            ActionLine(
                text: Text("syncNotice.iCloudFull"), tone: .attention, identifier: identifier,
                hint: Text("syncNotice.iCloudFull.hint"), action: onOpen
            )
        }
    }
}
