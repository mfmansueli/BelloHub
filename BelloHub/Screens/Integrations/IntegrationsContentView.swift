//
//  IntegrationsContentView.swift
//  BelloHub
//

import SwiftUI

/// Connected apps (Apple Calendar with the access flow), WhatsApp, the Instagram bio link (her booking link) and the
/// import of contacts (the import sheet of 4.6). Google Calendar is not shown until it is built (H9, D83): a "Coming
/// soon" row does nothing and invites an App Review rejection (guideline 2.1).
struct IntegrationsContentView: View {
    @State private var viewModel: IntegrationsViewModel

    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    init(calendar: CalendarIntegrationService, messagingChannel: MessagingChannel?, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: IntegrationsViewModel(
            calendar: calendar, messagingChannel: messagingChannel, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                calendars
                messaging
                clients
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("integrations.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: viewModel.refresh)
        .belloSheet(isPresented: Binding(get: { viewModel.showsImport }, set: viewModel.presentImport)) {
            ImportClientsView(
                businessRegionCode: profile.profile?.regionCode, clientTerm: profile.clientTerm,
                onViewClients: { viewModel.presentImport(false) }
            )
        }
    }

    // MARK: - Sections

    private var calendars: some View {
        SettingsSection(title: "integrations.section.calendars") {
            ListCard(dividerInset: 72) {
                appleCalendarRow
            }
        }
    }

    @ViewBuilder
    private var appleCalendarRow: some View {
        switch viewModel.summary.appleCalendar {
        case .deniedInSettings:
            Button(action: viewModel.openSettings) {
                SettingsRow(
                    icon: .calendar, area: .agenda, title: Text("integrations.apple"),
                    subtitle: Text("integrations.apple.denied"), showsChevron: true
                )
            }
            .accessibilityIdentifier("integrations.appleSettingsButton")
        default:
            ToggleRow(
                title: LocalizedStringResource("integrations.apple").resolved(in: locale),
                subtitle: (viewModel.appleCalendarOn
                    ? LocalizedStringResource("integrations.apple.on")
                    : LocalizedStringResource("integrations.apple.subtitle")).resolved(in: locale),
                isOn: Binding(get: { viewModel.appleCalendarOn }, set: { viewModel.setAppleCalendar(on: $0) }),
                identifier: "integrations.appleSwitch", tile: IconTile(icon: .calendar, area: .agenda)
            )
            .frame(minHeight: 64)
            .disabled(viewModel.isConnecting)
        }
    }

    private var messaging: some View {
        SettingsSection(title: "integrations.section.messaging") {
            ListCard(dividerInset: 72) {
                SettingsRow(
                    icon: .chat, area: .messages, title: Text("integrations.whatsapp"),
                    subtitle: Text(viewModel.summary.whatsApp == .connected
                                   ? "integrations.whatsapp.subtitle" : "integrations.whatsapp.messages")
                )
                .accessibilityIdentifier("integrations.whatsappRow")
                // Straight to the Instagram bio text and its Copy button (SET-19), not the booking page above it.
                NavigationLink(value: MoreRoute.shareLink) {
                    SettingsRow(
                        icon: .link, area: .agenda, title: Text("integrations.instagram"),
                        subtitle: Text("integrations.instagram.subtitle"), showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("integrations.instagramRow")
            }
        }
    }

    private var clients: some View {
        SettingsSection(title: "integrations.section.clients") {
            ListCard(dividerInset: 72) {
                Button { viewModel.presentImport(true) } label: {
                    SettingsRow(
                        icon: .download, area: .clients, title: Text("integrations.import"),
                        subtitle: Text("integrations.import.subtitle"), showsChevron: true
                    )
                }
                .accessibilityIdentifier("integrations.importButton")
            }
        }
    }
}
