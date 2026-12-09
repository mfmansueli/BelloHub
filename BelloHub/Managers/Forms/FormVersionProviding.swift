//
//  FormVersionProviding.swift
//  BelloHub
//

import Foundation

/// What making a link needs from her own forms (`FormsService`, FORMS-A): the stored version to publish, its lock
/// once the server has the first link, and her plan's rights. A protocol so the link service can be tested with a fake.
@MainActor
protocol FormVersionProviding: AnyObject {
    var currentAccess: FormsAccess { get }
    /// The current version of each of her forms, in the library's order.
    var forms: [CustomForm] { get }
    func load() async throws
    func version(_ version: Int, of formID: UUID) -> CustomForm?
    /// Locks the version once the server has its first link (`CustomForm.usedAt`).
    @discardableResult
    func markUsed(formID: UUID, version: Int) async throws -> CustomForm
    /// D227: one page of her consent document from the vault, to send before the link; nil when not on this iPhone.
    func consentPage(sha256: String) async throws -> ConsentPageImage?
}
