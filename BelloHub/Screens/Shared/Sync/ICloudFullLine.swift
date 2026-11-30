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
            Button(action: onOpen) {
                HStack(spacing: Spacing.sm) {
                    Image(icon: .cloud)
                        .iconFont(14, weight: .semibold)
                        .accessibilityHidden(true)
                    Text("syncNotice.iCloudFull")
                        .font(Typography.footnoteStrong)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(icon: .forward)
                        .iconFont(12, weight: .semibold)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.amberText)
                .padding(.horizontal, Spacing.row)
                .padding(.vertical, Spacing.sm)
                .frame(minHeight: Spacing.touchTarget)
                .background(Palette.amberBg, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("syncNotice.iCloudFull.hint"))
            .accessibilityIdentifier(identifier)
        }
    }
}
