//
//  StoreKitConfigurationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// `Config/BelloHub.storekit` (the local store of the scheme, copied byte for byte into the test bundle by
/// `scripts/sync-server-contract.sh`) against the plan as App Store Connect sells it (docs/02 D33, D42 and D59,
/// docs/store/README.md "Created in App Store Connect"): one group "Bello Hub Pro", the two product ids this build
/// reads from `Config/App.xcconfig`, one month and one year at the same level, the United States base prices, no
/// trial or introductory offer, no family sharing. Read as JSON, so a drift fails here instead of in a sandbox
/// purchase.
@Suite("StoreKit configuration")
struct StoreKitConfigurationTests {
    private final class BundleToken {}

    @Test("One group, Bello Hub Pro, with exactly the plan's two products and nothing else")
    func oneGroupWithTheTwoProducts() throws {
        let configuration = try loadConfiguration()

        #expect(configuration.products.isEmpty && configuration.nonRenewingSubscriptions.isEmpty)
        #expect(configuration.subscriptionGroups.count == 1)
        let group = try #require(configuration.subscriptionGroups.first)
        #expect(group.name == PlanProducts.groupName)
        #expect(Set(group.subscriptions.map(\.productID)) == Set(PlanProducts.current.all))
        #expect(group.subscriptions.allSatisfy { $0.subscriptionGroupID == group.id })
    }

    @Test("Monthly is one month and yearly one year, at the US base prices of D33, on the same level")
    func periodsPricesAndLevel() throws {
        let group = try #require(try loadConfiguration().subscriptionGroups.first)
        let monthly = try #require(group.subscriptions.first { $0.productID == PlanProducts.current.monthly })
        let yearly = try #require(group.subscriptions.first { $0.productID == PlanProducts.current.yearly })

        #expect(monthly.recurringSubscriptionPeriod == "P1M" && yearly.recurringSubscriptionPeriod == "P1Y")
        #expect(monthly.displayPrice == "14.99" && yearly.displayPrice == "149.99")
        // App Store Connect has both at level 1: the same plan, so switching is a crossgrade, not an upgrade.
        #expect(monthly.groupNumber == 1 && yearly.groupNumber == 1)
        #expect(group.subscriptions.allSatisfy { $0.type == "RecurringSubscription" })
    }

    @Test("No free trial, no introductory or promotional offer and no family sharing (D33, D42)")
    func noOffersAndNoFamilySharing() throws {
        let group = try #require(try loadConfiguration().subscriptionGroups.first)

        for product in group.subscriptions {
            #expect(product.introductoryOffer == nil, "\(product.productID) has an introductory offer")
            #expect(product.adHocOffers.isEmpty && product.codeOffers.isEmpty, "\(product.productID) has offers")
            #expect(product.familyShareable == false, "\(product.productID) is family shareable")
        }
    }

    // MARK: - Helpers

    private func loadConfiguration() throws -> Configuration {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "BelloHub", withExtension: "storekit"))
        return try JSONDecoder().decode(Configuration.self, from: Data(contentsOf: url))
    }

    /// The part of Xcode's StoreKit configuration format (version 4) the plan depends on.
    private struct Configuration: Decodable {
        let products: [Ignored]
        let nonRenewingSubscriptions: [Ignored]
        let subscriptionGroups: [Group]
    }

    private struct Group: Decodable {
        let id: String
        let name: String
        let subscriptions: [Subscription]
    }

    private struct Subscription: Decodable {
        let productID: String
        let recurringSubscriptionPeriod: String
        let displayPrice: String
        let groupNumber: Int
        let familyShareable: Bool
        let subscriptionGroupID: String
        let type: String
        let introductoryOffer: Ignored?
        let adHocOffers: [Ignored]
        let codeOffers: [Ignored]
    }

    /// Any JSON value whose content does not matter, only whether it is there.
    private struct Ignored: Decodable {
        init(from decoder: any Decoder) throws {}
    }
}
