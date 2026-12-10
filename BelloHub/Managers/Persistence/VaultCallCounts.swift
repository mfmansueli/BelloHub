//
//  VaultCallCounts.swift
//  BelloHub
//

#if DEBUG
/// How often the in-memory vault read the whole client list and the ledger, and how many clients it saved. An import
/// that read them again for every row would grow with the square of its size, and only a count shows that on a busy
/// Mac, where a timer mostly measures the wait for the main actor (`ClientRegistrationImportWorkTests`).
struct VaultCallCounts: Equatable, Sendable {
    var clientListReads = 0
    var ledgerReads = 0
    var clientSaves = 0
}
#endif
