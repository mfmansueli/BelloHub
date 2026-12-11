//
//  MoreTab.swift
//  BelloHub
//

import SwiftUI

/// The More tab: its own `NavigationStack` over a typed path, and the destination of every `MoreRoute`. `MainView`
/// puts this view in the tab and knows nothing else about the screens behind it. Destinations are resolved per
/// section so each switch stays short.
struct MoreTab: View {
    let onSignOut: () -> Void

    @Environment(ProfileService.self) private var profile
    /// Optional so a preview of the shell that does not inject a vault still builds; the app always provides one.
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(MainNavigation.self) private var navigation
    @Environment(ToastService.self) private var toasts

    var body: some View {
        @Bindable var navigation = navigation
        NavigationStack(path: $navigation.morePath) {
            MoreView()
                .navigationDestination(for: MoreRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: MoreRoute) -> some View {
        switch route.section {
        case .business: businessDestination(for: route)
        case .clients: clientsDestination(for: route)
        case .messages: messagesDestination(for: route)
        case .preferences: preferencesDestination(for: route)
        case .account: accountDestination(for: route)
        }
    }

    @ViewBuilder
    private func businessDestination(for route: MoreRoute) -> some View {
        switch route {
        case .products: RecordTemplateView(profile: profile, services: vault?.repository, tab: .visit)
        case .bookingPage: BookingSettingsView()
        case .shareLink: ShareLinkScreen()
        case .availability: AvailabilityView()
        case .credentials: CredentialsView()
        case .team: TeamView()
        default: ServicesView()
        }
    }

    @ViewBuilder
    private func messagesDestination(for route: MoreRoute) -> some View {
        switch route {
        case .sendQueueSettings: SendQueueSettingsView()
        default: QuickRepliesView()
        }
    }

    @ViewBuilder
    private func clientsDestination(for route: MoreRoute) -> some View {
        switch route {
        case .recordTemplate: RecordTemplateView(profile: profile, services: vault?.repository)
        case .formTemplates: FormsLibraryView()
        // Saved options and Products joined What to record (More canvas items 8, 9, 19; D292); track E removes the
        // doors (MoreRoute.personalization, .products).
        case .personalization: RecordTemplateView(profile: profile, services: vault?.repository)
        default: TagsView(profile: profile, clients: vault?.repository, merger: vault?.repository)
        }
    }

    @ViewBuilder
    private func preferencesDestination(for route: MoreRoute) -> some View {
        switch route {
        case .plan: PlanView(door: .plan)
        case .appearance: AppearanceView()
        case .notifications: NotificationSettingsView()
        case .aiSettings: AISettingsView()
        case .integrations: IntegrationsView()
        case .exportAll: ExportAllView()
        case .help: HelpView()
        default: PrivacyView()
        }
    }

    @ViewBuilder
    private func accountDestination(for route: MoreRoute) -> some View {
        switch route {
        case .languageRegion: LanguageRegionView()
        case .profession: ProfessionEditView(profile: profile, toasts: toasts)
        default: AccountView(onSignOut: onSignOut)
        }
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    let keys = KeyManager()
    MoreTab(onSignOut: {})
        .environment(ProfileService(vault: vault))
        .environment(vault)
        .environment(AppLockService(keyManager: keys))
        .environment(BookingSetupService(vault: vault))
        .environment(SubscriptionService.preview())
        .environment(PublishingService.preview)
        .environment(MainNavigation())
}
#endif
