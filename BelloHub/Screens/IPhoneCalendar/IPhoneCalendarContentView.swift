//
//  IPhoneCalendarContentView.swift
//  BelloHub
//

import SwiftUI

/// iPhone Calendar (MR-F2, D324): the two settings of one subject together, where Integrations was. "Show my
/// appointments" puts new appointments in the iPhone's calendar (with the system's access flow; refused, the row is the
/// way to Settings), and "Hide names" (from Privacy) writes "Bello Hub appointment" instead of the client and the
/// service, with the live line of how an event reads. Both save on change (R3).
struct IPhoneCalendarContentView: View {
    @State private var viewModel: IPhoneCalendarViewModel

    @Environment(\.locale) private var locale

    init(
        calendar: CalendarIntegrationService, notifications: NotificationSettingsService, toasts: ToastService? = nil
    ) {
        _viewModel = State(initialValue: IPhoneCalendarViewModel(
            calendar: calendar, notifications: notifications, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ListCard(dividerInset: 72) {
                    appointmentsRow
                    ToggleRow(
                        title: LocalizedStringResource("iPhoneCalendar.hideNames").resolved(in: locale),
                        subtitle: LocalizedStringResource("privacy.hideNames.subtitle").resolved(in: locale),
                        isOn: Binding(get: { viewModel.hidesNames }, set: viewModel.setHidesNames),
                        identifier: "iPhoneCalendar.hideNamesSwitch", tile: IconTile(icon: .lash, area: .agenda)
                    )
                    .frame(minHeight: 64)
                }
                if viewModel.hidesNames {
                    // Spoken without the " · " of the event title it quotes (W8 audit).
                    LiveResultLine(text: Text(spoken: liveLine, locale: locale), identifier: "iPhoneCalendar.live")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("iPhoneCalendar.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: viewModel.refresh)
    }

    // MARK: - Rows

    @ViewBuilder
    private var appointmentsRow: some View {
        switch viewModel.access {
        case .deniedInSettings:
            Button(action: viewModel.openSettings) {
                SettingsRow(
                    icon: .calendar, area: .agenda, title: Text("iPhoneCalendar.show"),
                    subtitle: Text("iPhoneCalendar.denied"), showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("iPhoneCalendar.settingsButton")
        case .on, .off:
            ToggleRow(
                title: LocalizedStringResource("iPhoneCalendar.show").resolved(in: locale),
                subtitle: LocalizedStringResource("iPhoneCalendar.show.subtitle").resolved(in: locale),
                isOn: Binding(get: { viewModel.showsAppointments }, set: viewModel.setShowsAppointments),
                identifier: "iPhoneCalendar.showSwitch", tile: IconTile(icon: .calendar, area: .agenda)
            )
            .frame(minHeight: 64)
            .disabled(viewModel.isConnecting)
        }
    }

    // MARK: - Texts

    /// "In your calendar: “Bello Hub appointment · 10:00–11:00”": a sample hour in her clock format.
    private var liveLine: String {
        IPhoneCalendarLiveLine.text(locale: locale)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        IPhoneCalendarContentView(
            calendar: CalendarIntegrationService(),
            notifications: NotificationSettingsService(permissions: PermissionService())
        )
    }
}
#endif
