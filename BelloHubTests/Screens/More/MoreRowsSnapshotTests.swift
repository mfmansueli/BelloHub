//
//  MoreRowsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Track E's rows in every snapshot cell (`ComponentSnapshot`): a More row with its longest status line, the profile
/// card (plain and on the hero), the iPhone Calendar door of Privacy and Notifications, and the profession checked list
/// of the setup and Account, each in its language's longest words.
@MainActor
@Suite("More rows snapshots")
struct MoreRowsSnapshotTests {
    @Test("More's rows, the profile card, the calendar door and the profession list fit everywhere")
    func sweep() async {
        await ComponentSnapshot("MoreRows")
            .state("More row, longest status") { context in
                SettingsRow(
                    icon: SettingsItem.iPhoneCalendar.icon, area: SettingsItem.iPhoneCalendar.area,
                    title: Text(verbatim: context.string("iPhoneCalendar.title")),
                    status: Text(verbatim: SettingsStatusText.sendQueue(
                        remindersOn: true, reminderTime: "18:00", locale: context.locale
                    )),
                    showsChevron: true
                )
            }
            .state("profile card") { context in
                ProfileHeaderLabel(name: "Maria Silva", headline: context.string("account.field.profession"))
            }
            .state("profile card on the hero") { context in
                ProfileHeaderLabel(
                    name: "Maria Silva", headline: context.string("account.field.profession"), isOnHero: true
                )
            }
            .state("calendar door") { context in
                LinkedSettingRow(
                    icon: .calendar, area: .agenda, title: Text(verbatim: context.string("iPhoneCalendar.title")),
                    value: Text(verbatim: SettingsStatusText.iPhoneCalendar(
                        isOn: true, hidesNames: true, locale: context.locale
                    ))
                )
            }
            .state("profession list") { context in
                ProfessionChoiceList(
                    entries: professions(context), isSelected: { $0 == .esthetician }, identifierPrefix: "profession",
                    onToggle: { _ in }
                )
            }
            .sweep()
    }

    private func professions(_ context: SnapshotContext) -> [ProfessionEntry] {
        let catalog = try? ProfessionCatalog.loadBundled(localization: AppLocalization(resolving: context.locale))
        return Array((catalog?.entries ?? []).prefix(4))
    }
}
