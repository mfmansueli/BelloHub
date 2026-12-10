//
//  AddOnRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// An add-on's row in the Add-ons block of Services (D262) in every snapshot cell (`ComponentSnapshot`): its name, then
/// "+15 min · +$25 · with Brows", and a grey "Switched off" line when it is off.
@MainActor
@Suite("AddOnRow snapshots")
struct AddOnRowSnapshotTests {
    @Test("The row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("AddOnRow")
            .state("with a price and two services") { context in
                AddOnRow(
                    addOn: Self.addOn(price: 25), showsWith: ["Brow shaping", "Lash lift"],
                    formatters: context.formatters
                )
            }
            .state("with every service") { context in
                AddOnRow(addOn: Self.addOn(price: nil), showsWith: [], formatters: context.formatters)
            }
            .state("off") { context in
                AddOnRow(addOn: Self.addOn(price: 25, isOffered: false), showsWith: [], formatters: context.formatters)
            }
            .sweep()
    }

    private static func addOn(price: Decimal?, isOffered: Bool = true) -> AddOn {
        AddOn(id: UUID(), name: "Henna", minutes: 15, priceAmount: price, isOffered: isOffered, position: 0)
    }
}
