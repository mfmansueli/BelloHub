//
//  FormsAccess.swift
//  BelloHub
//

/// What she may do with her own forms on her plan (D121), with no IO: one owner for the Pro rule. Creating, editing
/// and sending her own forms (the builder, the profession templates) need Bello Hub Pro. Reading her forms, the
/// answers and their results, exporting them, previewing a form, and the links already sent are never locked, so when
/// Pro ends nothing disappears and renewing restores everything at once. The health form is always free.
struct FormsAccess: Equatable, Sendable {
    let hasPro: Bool
    /// The plan was read. Before that nothing says "your Pro ended".
    let isKnown: Bool

    init(hasPro: Bool, isKnown: Bool = true) {
        self.hasPro = hasPro
        self.isKnown = isKnown
    }

    /// An active plan or its grace period counts; no plan, a payment problem, a revoked plan, or a state not read
    /// yet do not. The screens show the Pro sheet, never a dead button, so "not read yet" costs one sheet at most.
    init(state: SubscriptionState) {
        hasPro = state.hasActivePlan
        isKnown = state != .unknown
    }

    var canCreate: Bool { hasPro }
    var canEdit: Bool { hasPro }
    var canSend: Bool { hasPro }
    /// Her forms, the answers received and their results.
    var canRead: Bool { true }
    var canExport: Bool { true }
    var canPreview: Bool { true }
    /// The health form is free on every plan.
    var canUseHealthForm: Bool { true }
    /// She has forms of her own and no plan: the library and the pages say what still works.
    func hasEnded(ownsForms: Bool) -> Bool { isKnown && !hasPro && ownsForms }
    /// A form she opens without Pro shows read-only, with Edit and Send asking for Pro.
    var opensReadOnly: Bool { !canEdit }
}
