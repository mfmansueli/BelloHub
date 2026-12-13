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

    var canCreate: Bool { hasPro }
    var canEdit: Bool { hasPro }
    var canSend: Bool { hasPro }
    /// She has forms of her own and no plan: the library and the pages say what still works.
    func hasEnded(ownsForms: Bool) -> Bool { isKnown && !hasPro && ownsForms }
}
