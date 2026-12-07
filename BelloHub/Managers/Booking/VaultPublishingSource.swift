//
//  VaultPublishingSource.swift
//  BelloHub
//

import Foundation

/// Reads her profile, services, hours, policies, agenda, blocks and her own avatar photo from the vault, her inbox
/// key from the key manager, and her reminder hour from her notification prefs. The agenda is read from a day back to
/// the end of the booking window (the server drops the past itself). The photo is hers only (`PagePhotoReader` takes
/// her profile's id), and only while she shows it.
@MainActor
struct VaultPublishingSource: PublishingSource {
    private let vault: VaultService
    private let keys: any InboxKeyProviding
    private let catalogs: any HealthFormCatalogProviding
    private let windowDays: Int
    private let signInPhone: @MainActor () -> String?
    private let pagePhotos: PagePhotoReader
    private let prefs: any NotificationPrefsStoring

    /// `signInPhone` reads her sign-in phone from the session, the stand-in for her clients' WhatsApp (D62-1).
    init(
        vault: VaultService,
        keys: any InboxKeyProviding,
        catalogs: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        windowDays: Int = 400,
        signInPhone: @escaping @MainActor () -> String? = { nil },
        pagePhotos: PagePhotoReader = PagePhotoReader(),
        prefs: any NotificationPrefsStoring = InMemoryNotificationPrefsStore()
    ) {
        self.vault = vault
        self.keys = keys
        self.catalogs = catalogs
        self.windowDays = windowDays
        self.signInPhone = signInPhone
        self.pagePhotos = pagePhotos
        self.prefs = prefs
    }

    func inputs(now: Date) async throws -> PublishInputs {
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        guard let profile = try await repository.profile() else { throw PublishSourceError.noProfile }
        let inboxKey: InboxPublicKey
        do {
            inboxKey = try keys.currentInboxPublicKey()
        } catch {
            throw PublishSourceError.locked
        }
        let range = DateInterval(start: now.addingTimeInterval(-86_400), duration: Double(windowDays) * 86_400)
        let stored = try await repository.availability()
        let setup = try await repository.bookingSetup() ?? .starter(now: now)
        return PublishInputs(
            profile: profile,
            services: try await repository.services(),
            addOns: try await repository.addOns(),
            credentials: try await repository.credentials(),
            setup: setup,
            availability: stored ?? .starter(timeZoneID: profile.timeZoneID),
            appointments: try await repository.loadAppointments(in: range),
            blocks: try await repository.loadTimeBlocks(in: range),
            inboxKey: inboxKey,
            healthForm: try await healthForm(profile: profile, repository: repository, now: now),
            bookingConsent: BookingConsentChoice.consent(
                template: try await repository.recordTemplate(), professions: profile.professions,
                forms: try await repository.customForms()
            ),
            signInPhoneE164: signInPhone(),
            ownPhotoJPEG: setup.page.showsPhoto
                ? try await pagePhotos.photo(profileID: profile.id, in: repository) : nil,
            reminderTimeMinutes: prefs.load().reminderTimeMinutes
        )
    }

    /// The form she asks today in every booking language, so the page can ask it (docs/10 section 5). A professional
    /// who never opened the form editor gets her professions' default, stored as version 1 at once
    /// (`currentHealthFormTemplate`): a client may answer it from the page, and the answer must find its questions.
    /// A bundle without catalogs publishes no form rather than failing the whole page.
    private func healthForm(
        profile: ProfessionalProfile, repository: any FormTemplateRepository, now: Date
    ) async throws -> HealthFormPublication? {
        let locales = PublishPayloads.bookingLocales(profile)
        var byLocale: [AppLocalization: HealthFormCatalog] = [:]
        var noneLabels: [AppLocalization: String] = [:]
        for locale in locales {
            guard let catalog = try? catalogs.catalog(for: locale) else { continue }
            byLocale[locale] = catalog
            var none = LocalizedStringResource("health.answer.none")
            none.locale = locale.locale
            noneLabels[locale] = String(localized: none)
        }
        guard let business = locales.first.flatMap({ byLocale[$0] }) else { return nil }
        let template = try await repository.currentHealthFormTemplate(
            catalog: business, professions: profile.professions, now: now
        )
        return HealthFormPublication(template: template, catalogs: byLocale, noneLabels: noneLabels)
    }

    func forget() {
        pagePhotos.forget()
    }

    /// Her reminder hour lives outside the vault: `NotificationSettingsService` tells the publisher when it changes.
    func changes() -> AsyncStream<Void> {
        guard let repository = vault.repository else { return AsyncStream { $0.finish() } }
        // Any vault write re-emits the appointments stream, which makes it a change signal for everything.
        let source = repository.appointments(in: DateInterval(start: .distantPast, end: .distantPast))
        return AsyncStream { continuation in
            let task = Task {
                for await _ in source { continuation.yield() }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
