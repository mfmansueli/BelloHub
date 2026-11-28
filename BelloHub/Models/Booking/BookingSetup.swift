//
//  BookingSetup.swift
//  BelloHub
//

import Foundation

/// The booking page switches and its two policies, in one value (S5). One per vault, stored in the clear: nothing in
/// it is clinical. The server keeps the published copy; this one is what she edits.
///
/// The slug is her **chosen** address, not a claim: the server decides who owns an address when she goes online (S8),
/// so a saved slug can still turn out to be taken then.
struct BookingSetup: Identifiable, Hashable, Codable, Sendable {
    /// There is exactly one per vault, so a second device syncing cannot create a second one.
    static let singletonID = UUID(uuidString: "B3110000-0000-4000-8000-000000000003") ?? UUID()

    let id: UUID
    var page: BookingPageSettings
    var cancellation: CancellationPolicy
    var noShow: NoShowPolicy
    /// The address she picked (`bellohub.app/<slug>`), lowercase, already valid by `BookingSlug`. Nil until she picks.
    var slug: String?
    /// Where she works ("Where you work"): nil until she saves an address. Optional and added later, so a setup stored
    /// before it reads as nil.
    var location: BusinessLocation?
    /// "WhatsApp for clients" (D62-1): the number every "message her" button of the page opens. Nil until she chose
    /// one (her sign-in phone stands in, `ClientWhatsApp`); empty when she chose to show none. Added later, so a setup
    /// stored before it reads as nil.
    var clientWhatsAppE164: String?
    /// Where she sees clients (D115): nil until she chose, read as `studio` (`WorkplaceMode.resolved`). Added later,
    /// so a setup stored before it reads as nil.
    var workplaceMode: WorkplaceMode?
    /// The area she covers for home visits ("South Side and downtown"), plain text, public, at most
    /// `serviceAreaLimit` characters. Nil or empty: none. Added later, like `workplaceMode`.
    var serviceArea: String?
    var updatedAt: Date

    static let serviceAreaLimit = 80

    /// The mode she chose, `studio` when she never chose.
    var resolvedWorkplaceMode: WorkplaceMode { WorkplaceMode.resolved(workplaceMode) }

    init(
        page: BookingPageSettings = .standard,
        cancellation: CancellationPolicy = .standard,
        noShow: NoShowPolicy = .standard,
        slug: String? = nil,
        location: BusinessLocation? = nil,
        clientWhatsAppE164: String? = nil,
        workplaceMode: WorkplaceMode? = nil,
        serviceArea: String? = nil,
        updatedAt: Date
    ) {
        self.id = Self.singletonID
        self.page = page
        self.cancellation = cancellation
        self.noShow = noShow
        self.slug = slug
        self.location = location
        self.clientWhatsAppE164 = clientWhatsAppE164
        self.workplaceMode = workplaceMode
        self.serviceArea = serviceArea
        self.updatedAt = updatedAt
    }

    /// What a new professional starts with: the prototype's defaults, nothing chosen yet.
    static func starter(now: Date) -> BookingSetup {
        BookingSetup(updatedAt: now)
    }
}
