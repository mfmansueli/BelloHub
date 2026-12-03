//
//  SetupView.swift
//  BelloHub
//

import SwiftUI

/// The `setup` stage of the app: builds the starting draft from what the phone says, loads the profession catalog of
/// her language and hands both to `OnboardingView`. Kept apart from `RootView` so the ViewModel is made once.
struct SetupView: View {
    @State private var viewModel: OnboardingViewModel?
    let onFinished: @MainActor () -> Void
    let onExit: () -> Void

    init(
        profile: ProfileService, regions: RegionCatalog, suggestedName: String? = nil,
        progress: OnboardingProgressStore? = nil, bookingSetup: BookingSetupService? = nil, signInPhone: String? = nil,
        signInMethod: SignInMethod? = nil, accountCheck: SetupAccountCheck? = nil, slugCheck: SlugCheck? = nil,
        toasts: ToastService? = nil,
        iCloudSync: (@MainActor () -> Bool)? = nil,
        onBookingSetupNotSaved: @escaping @MainActor () -> Void = {},
        onFinished: @escaping @MainActor () -> Void,
        onExit: @escaping () -> Void
    ) {
        self.onFinished = onFinished
        self.onExit = onExit
        // The region and time zone come from the iPhone; the business language starts as the language she reads the
        // app in, and the catalog (professions, services, fields she reads now) is in that language too. A region with
        // no preset borrows the closest one by the iPhone's own language (a Dutch iPhone gets the British preset, as
        // docs/16 says), not by the interface, which reads American English for any language we do not speak.
        let interface = InterfaceLocale.localization
        var draft = OnboardingDraft.initial(
            regions: regions, deviceRegion: Locale.current.region?.identifier,
            languageCode: Locale.current.language.languageCode?.identifier ?? interface.languageCode,
            preferredLanguages: [interface.rawValue], deviceTimeZoneID: TimeZone.current.identifier
        )
        // Apple gives the name once, on the first sign-in; she can edit it on the About-you step.
        if let suggestedName { draft.displayName = suggestedName }
        let catalog = Self.catalog(in: interface)
        _viewModel = State(initialValue: catalog.map {
            OnboardingViewModel(
                draft: draft, catalog: $0, profile: profile, regions: regions, progress: progress,
                bookingSetup: bookingSetup, signInPhone: signInPhone, signInMethod: signInMethod,
                accountCheck: accountCheck, slugCheck: slugCheck, toasts: toasts, iCloudSync: iCloudSync,
                onBookingSetupNotSaved: onBookingSetupNotSaved,
                onFinished: onFinished
            )
        })
    }

    /// The professions and the suggested services, with the words of the language she reads the app in. Which services
    /// are suggested follows her business country.
    private static func catalog(in localization: AppLocalization) -> SetupCatalog? {
        guard let professions = try? ProfessionCatalog.loadBundled(localization: localization),
              let services = try? ServiceCatalog.loadBundled(localization: localization) else { return nil }
        return SetupCatalog(professions: professions, services: services)
    }

    var body: some View {
        if let viewModel {
            OnboardingView(viewModel: viewModel, onExit: onExit)
        } else {
            StorageUnavailableView()
        }
    }
}
