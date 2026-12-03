//
//  DataExportService.swift
//  BelloHub
//

import Foundation
import Observation

/// Export all my data (7.8, D18): reads the vault, builds the ZIP on the device and writes it to a protected temp
/// file for the share sheet. The file is removed when the screen is done with it. Nothing goes to a server.
@MainActor
@Observable
final class DataExportService {
    private(set) var isPreparing = false
    private(set) var errorMessage: String?
    /// The archive ready to share, until `discard()`.
    private(set) var file: ProtectedTemporaryFile?

    private let vault: VaultService
    private let now: @Sendable () -> Date
    private let catalogProvider: any HealthFormCatalogProviding

    init(
        vault: VaultService, now: @escaping @Sendable () -> Date = { Date() },
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider()
    ) {
        self.vault = vault
        self.now = now
        self.catalogProvider = catalogProvider
    }

    /// Reads everything and builds the archive. Returns the file, or nil with `errorMessage` set.
    @discardableResult
    func prepare(
        contents: ExportContents, locale: Locale, profile: ProfessionalProfile?
    ) async -> ProtectedTemporaryFile? {
        guard !isPreparing else { return file }
        isPreparing = true
        errorMessage = nil
        defer { isPreparing = false }
        discard()
        do {
            let formatters = Formatters(
                locale: locale,
                timeZone: profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current,
                currencyCode: profile?.currencyCode ?? "EUR",
                firstWeekday: profile?.firstWeekday
            )
            var snapshot = try await Self.snapshot(from: vault, includesPhotos: contents.includesPhotos)
            snapshot.formLines = try await formLines(snapshot.healthForms, locale: locale, formatters: formatters)
            let builder = ExportBundleBuilder(formatters: formatters, locale: locale, now: now())
            let pdf = SummaryPDFRenderer().render(builder.summary(snapshot))
            let archive = ZipWriter(now: now()).archive(builder.entries(snapshot, pdf: pdf, contents: contents))
            let written = try ProtectedTemporaryFile.write(archive, named: builder.archiveName())
            file = written
            return written
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "export.error",
                defaultValue: "Couldn't prepare the export. Check your iPhone's storage and try again."
            ))
            return nil
        }
    }

    /// Deletes the temp file (the screen leaves, or the share sheet closed).
    func discard() {
        file?.remove()
        file = nil
    }

    // MARK: - Reading

    /// Each health form's answers with the questions of the version she answered, in the export's language
    /// (`HealthAnswerSummary`, as in the one-client export). A catalog that cannot be read fails the export (she
    /// prepares it again): a data-portability copy with the forms listed and their answers blank is not her data
    /// (toasts.md section 4.3, S31).
    private func formLines(
        _ forms: [HealthForm], locale: Locale, formatters: Formatters
    ) async throws -> [UUID: [ExportFormLine]] {
        guard !forms.isEmpty, let repository = vault.repository else { return [:] }
        let catalog = try catalogProvider.catalog(for: AppLocalization(locale: locale))
        let templates = try await repository.healthFormTemplates()
        let word: (String.LocalizationValue) -> String = {
            String(localized: LocalizedStringResource($0, locale: locale))
        }
        let labels = HealthAnswerSummary.Labels(
            yes: word("health.answer.yes"), no: word("health.answer.no"), none: word("health.answer.none"),
            notAnswered: word("health.answer.notAnswered")
        )
        var lines: [UUID: [ExportFormLine]] = [:]
        for form in forms {
            let rows = HealthAnswerSummary.rows(
                form: form, template: HealthFormTemplateRules.template(forVersion: form.formVersion, in: templates),
                catalog: catalog, labels: labels, list: formatters.list
            )
            lines[form.id] = rows.map { ExportFormLine(question: $0.name, answer: $0.value) }
        }
        return lines
    }

    static func snapshot(from vault: VaultService, includesPhotos: Bool) async throws -> ExportSnapshot {
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        var snapshot = ExportSnapshot()
        snapshot.profile = try await repository.profile()
        snapshot.clients = try await repository.allClients()
        snapshot.tags = try await repository.tags()
        snapshot.services = try await repository.services()
        snapshot.appointments = try await repository.loadAppointments(in: DateInterval(
            start: .distantPast, end: .distantFuture
        ))
        snapshot.products = try await repository.products()
        snapshot.credentials = try await repository.credentials()
        snapshot.messageLogs = try await repository.messageLogs(since: .distantPast)
        snapshot.plans = try await repository.allSessionPlans()
        snapshot.customForms = try await repository.customForms()
        snapshot.formDrafts = try await repository.customFormDrafts()
        snapshot.formLinks = try await repository.formLinks()
        for client in snapshot.clients {
            snapshot.records += try await repository.records(for: client.id)
            snapshot.healthForms += try await repository.healthForms(for: client.id)
            snapshot.consents += try await repository.consents(for: client.id)
            snapshot.patchTests += try await repository.patchTests(for: client.id)
            snapshot.incidents += try await repository.incidents(for: client.id)
            snapshot.formResponses += try await repository.formResponses(for: client.id)
            guard includesPhotos else { continue }
            for photo in try await repository.photos(for: client.id) {
                snapshot.photos.append((photo, try await repository.photoData(id: photo.id)))
            }
        }
        guard includesPhotos else { return snapshot }
        for photo in try await repository.allAvatarPhotos() {
            guard let data = try await repository.avatarPhotoData(ownerID: photo.ownerID) else { continue }
            snapshot.avatarPhotos.append((photo, data))
            if let original = try await repository.avatarPhotoOriginal(ownerID: photo.ownerID) {
                snapshot.avatarOriginals[photo.ownerID] = original.image
            }
        }
        return snapshot
    }
}
