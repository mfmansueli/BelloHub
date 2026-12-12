//
//  UITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// Ready-made states for UI tests (`-uiSeed onboarded`, `-uiSeed clients`). DEBUG only. A test that wants the
/// onboarding itself does not seed: it launches clean and walks it. `clients` is `onboarded` plus the demo clients
/// (`ClientsFixtures`).
enum UITestSeeding {
    static let userID = "dev-5511987654321"
    static let phone = "+5511987654321"

    /// The client `-uiSeed clientWithHealth` creates, so `-uiRoute health` can open her Health and consent screen.
    static let healthClientID = UUID(uuidString: "C0FFEE00-0000-4000-8000-000000000001") ?? UUID()

    /// The services of the seeded workspace. Not the catalog's, so a change of the suggestions never changes what
    /// hundreds of tests look for.
    private static let services = [
        DraftService(name: "Glow Facial", category: "Facial", minutes: 60, sharesAftercare: false),
        DraftService(name: "Deep Cleansing", category: "Facial", minutes: 75, sharesAftercare: false)
    ]

    /// The setup saves every service with no value (D259); this one gets its value as she would set it in Services, so
    /// the seeded page meets the go-online minimums (D215, D256: a switched-on service with a time and a value).
    private static let pricedService = (name: "Deep Cleansing", amount: Decimal(180))

    /// The setup's result with `pricedService` valued.
    private static func priced(_ built: OnboardingResult) -> OnboardingResult {
        let services = built.services.map { service in
            var priced = service
            if service.name == pricedService.name { priced.priceAmount = pricedService.amount }
            return priced
        }
        return OnboardingResult(profile: built.profile, services: services, tags: built.tags, template: built.template)
    }

    /// A signed-in professional with her workspace set up, so a test can start on the locked screen or the app.
    /// `clientWithHealth` adds one client with nothing in her health record yet; `clients` adds the demo clients.
    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        SessionUITestSeeding.seedIfRequested(options: options)
        await ImportUITestSeeding.seedIfRequested(dependencies, options: options)
        await CatalogUITestSeeding.seedIfRequested(dependencies)
        await CalendarUITestSeeding.seedIfRequested(dependencies)
        await AppointmentUITestSeeding.seedIfRequested(dependencies, options: options)
        await seedWorkspaceIfRequested(dependencies, options: options)
        // After the workspace, so Home's visits are of its "Glow Facial": seeded before it, Home made a second one
        // and Choose service showed it twice, once under "No category".
        await HomeUITestSeeding.seedIfRequested(dependencies)
        // W5 closing: after every seed, so the seeds' own writes never trip it (`-uiVaultWrites failAppointmentOnce`).
        VaultWriteTestHook.armIfRequested()
    }

    /// The onboarded workspace (`-uiSeed onboarded` and the seeds built on it), then the single features' seeds.
    @MainActor
    private static func seedWorkspaceIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        // "onboardedNoAddress": her own place chosen, no address yet. "onboardedNoPrices": her link saved and no
        // service with a value (D261: what Go online shows in place).
        let seeds = [
            "onboarded", "onboardedNoAddress", "onboardedNoPrices", "clientWithHealth", "clients", "doubledClient",
            "appointments"
        ]
        guard let seed = options.seed, seeds.contains(seed), !options.keepsState
        else { return }
        let defaults = dependencies.defaults
        let user = AuthUser(id: userID, phoneE164: phone)
        defaults.set(try? JSONEncoder().encode(user), forKey: DefaultsKey.localDevUser)
        defaults.set(userID, forKey: DefaultsKey.setupCompletedUserID)

        // The profile's language is the one the test launched in (`-uiLocale`), as after a real onboarding, so screens
        // that read it (profession name, record fields, quick replies) speak that language. The services are fixed, in
        // English, whatever the catalog suggests: tests in every localization look for "Glow Facial".
        let localization = options.uiLocaleID.flatMap(AppLocalization.init(rawValue:)) ?? .en
        guard let professions = try? ProfessionCatalog.loadBundled(localization: .en),
              let suggestions = try? ServiceCatalog.loadBundled(localization: .en),
              let preset = try? RegionCatalog.loadBundled().preset(for: "BR") else { return }
        var draft = OnboardingDraft(preset: preset, timeZoneID: "America/Sao_Paulo", localization: localization)
        draft.displayName = "Maria Silva"
        draft.professions = [.esthetician]
        draft.customServices = Self.services
        draft.selectedTagKeys = Set(OnboardingSuggestions.tags(for: draft.professions, in: professions)
            .filter(\.selected).map(\.key))
        // `-uiSeed onboardedNoPrices`: the setup's services as saved, none with a value, so the only thing her page
        // misses is the prices (D256, D261: Set prices, Go online validating in place).
        let built = OnboardingBuilder.build(
            draft: draft, catalog: SetupCatalog(professions: professions, services: suggestions), now: Date()
        )
        let result = seed == "onboardedNoPrices" ? built : priced(built)
        try? dependencies.keyManager.prepare(createIfMissing: true)
        try? await dependencies.vault.repository?.saveOnboarding(result)
        var setup = dependencies.bookingSetup.setup
        // Her own place, chosen as in the setup, so the page meets the go-online minimums (D215).
        setup.workplaceMode = .studio
        setup.location = seed == "onboardedNoAddress" ? nil : BusinessLocation(
            street: "Rua Augusta 1200", postalCode: "01304-001", city: "São Paulo", countryCode: "BR"
        )
        if seed == "onboardedNoPrices" { setup.slug = "maria-silva" }
        try? await dependencies.bookingSetup.saveSetup(setup)
        if seed == "clientWithHealth" {
            let client = Client(id: healthClientID, name: "Ana Costa", createdAt: Date())
            _ = try? await dependencies.vault.repository?.save(client)
        }
        if seed == "clients" || seed == "doubledClient", let repository = dependencies.vault.repository {
            _ = try? await ClientsFixtures.seed(into: repository, now: Date())
            // D208: Camila filed again on another device, with her number.
            if seed == "doubledClient" {
                let copy = Client(name: "Camila Rocha", phoneE164: "+5511955550003", createdAt: Date())
                _ = try? await repository.save(copy)
            }
        }
        if options.uiInbox == UITestInboxRepository.Scenario.newClientHeld.rawValue {
            // The service the held requests ask for, priced, so Home and Plan say what they are worth (D61).
            try? await dependencies.vault.repository?.save([UITestInboxFixtures.heldService])
        }
        await seedFeatures(dependencies, options: options)
    }

    /// The seeds of single features, on top of the onboarded workspace.
    @MainActor
    private static func seedFeatures(_ dependencies: AppDependencies, options: LaunchOptions) async {
        await TreatmentFlowUITestSeeding.seedIfRequested(dependencies)
        await RecordUITestSeeding.seedIfRequested(dependencies)
        await FormReviewUITestSeeding.seedIfRequested(dependencies)
        await HealthFormUITestSeeding.seedIfRequested(dependencies)
        await DocumentsUITestSeeding.seedIfRequested(dependencies)
        await ConsentByLinkUITestSeeding.seedIfRequested(dependencies)
        await ClientModeUITestSeeding.seedIfRequested(dependencies)
        await CareMomentsUITestSeeding.seedIfRequested(dependencies)
        await PerformanceUITestSeeding.seedIfRequested(dependencies)
        await CalendarUITestSeeding.switchServicesOffIfRequested(dependencies)
        await AvatarPhotoUITestSeeding.seedIfRequested(dependencies)
        await SendQueueUITestSeeding.seedIfRequested(dependencies, options: options)
        // One stub per canvas track (master build plan, W2): each track fills only its own.
        await BookingPageUITestSeeding.seedIfRequested(dependencies, options: options)
        await RecordSetupUITestSeeding.seedIfRequested(dependencies, options: options)
        await ClientRecordUITestSeeding.seedIfRequested(dependencies, options: options)
        await BeforeVisitUITestSeeding.seedIfRequested(dependencies, options: options)
        await SchedulingUITestSeeding.seedIfRequested(dependencies, options: options)
        await MoreUITestSeeding.seedIfRequested(dependencies, options: options)
        await DevicesUITestSeeding.seedIfRequested(dependencies, options: options)
    }
}
#endif
