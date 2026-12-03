//
//  HomeHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of Home: the greeting, the date, and her avatar, which opens Quick access. While iCloud is full the avatar
/// carries the amber cloud badge and VoiceOver says so (HOME-2).
struct HomeHeader: View {
    let now: Date
    let formatters: Formatters
    let onQuickAccess: () -> Void

    @Environment(ProfileService.self) private var profile
    @Environment(SyncStatusService.self) private var iCloud: SyncStatusService?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                greeting
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("home.greeting")
                Text(verbatim: formatters.weekdayDayMonth(now))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("home.date")
            }
            Spacer(minLength: Spacing.sm)
            if let person = profile.profile { avatar(person) }
        }
    }

    /// Smaller at the largest text sizes, never hidden, so Quick access is always one tap away.
    private func avatar(_ person: ProfessionalProfile) -> some View {
        Button(action: onQuickAccess) {
            PhotoAvatar(name: person.displayName, ownerID: person.id, size: avatarSize)
                .warningBadge(.cloud, isShown: iCloudIsFull, diameter: avatarSize)
                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                .contentShape(Circle())
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text("quickAccess.title"))
        .accessibilityValue(iCloudIsFull ? Text("syncNotice.iCloudFull") : Text(verbatim: ""))
        .accessibilityHint(Text("quickAccess.hint"))
        .accessibilityIdentifier("home.avatarButton")
    }

    private var avatarSize: CGFloat { typeSize.isAccessibilitySize ? 44 : 48 }

    private var iCloudIsFull: Bool {
        iCloud.map { ICloudSyncLines.showsFullNotice($0.status) } ?? false
    }

    private var greeting: Text {
        let name = profile.profile?.firstName ?? ""
        switch DayGreeting.at(now, calendar: formatters.calendar) {
        case .morning:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.morning", defaultValue: "Good morning, \(name)"
            ), locale: locale)
        case .afternoon:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.afternoon", defaultValue: "Good afternoon, \(name)"
            ), locale: locale)
        case .evening:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.evening", defaultValue: "Good evening, \(name)"
            ), locale: locale)
        }
    }
}
