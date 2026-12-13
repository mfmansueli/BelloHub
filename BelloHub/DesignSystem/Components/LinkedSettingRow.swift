//
//  LinkedSettingRow.swift
//  BelloHub
//

import SwiftUI

/// One setting, one home (More canvas R10, D276): where a setting is shown but not kept, a row with its name, its
/// current value and where it lives ("Client reminders · On, the day before at 18:00 · in Messages to send"), with a
/// chevron to its home. Built on `SettingsRow`. The label of the caller's `NavigationLink`, which carries the
/// identifier and opens the home.
struct LinkedSettingRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    /// The current value, as its home says it.
    let value: Text
    /// Where it is changed ("In Messages to send"), worded by the caller; nil when the value already says it ("Hidden ·
    /// in iPhone Calendar").
    var home: Text?

    var body: some View {
        SettingsRow(icon: icon, area: area, title: title, subtitle: value, status: home, showsChevron: true)
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: 72) {
        LinkedSettingRow(
            icon: .bell, area: .messages, title: Text(verbatim: "Client reminders"),
            value: Text(verbatim: "On, the day before at 18:00"), home: Text(verbatim: "In Messages to send")
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
