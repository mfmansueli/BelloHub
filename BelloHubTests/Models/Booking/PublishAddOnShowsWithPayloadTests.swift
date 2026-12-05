//
//  PublishAddOnShowsWithPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D190: an add-on's "Shows with" reaches the page as two lists, and an add-on for every service sends neither, the
/// same payload as an older app.
@Suite("PublishPayloads: add-ons Shows with")
struct PublishAddOnShowsWithPayloadTests {
    private let facialID = UUID(uuidString: "11111111-1111-4111-8111-111111111111") ?? UUID()

    private func sentAddOn(_ change: (inout AddOn) -> Void) throws -> PublishProfileRequest.AddOn {
        var inputs = makePublishInputs()
        var addOn = try #require(inputs.addOns.first)
        change(&addOn)
        inputs.addOns = [addOn]
        return try #require(PublishPayloads.profile(inputs, now: TestClock.now).profile.addOns.first)
    }

    @Test("The payload carries both lists, ids in lower case")
    func bothLists() throws {
        let sent = try sentAddOn {
            $0.showsWithServiceIDs = [facialID]
            $0.showsWithCategories = ["Face", "Brows"]
        }
        #expect(sent.showsWithServiceIDs == [facialID.uuidString.lowercased()])
        #expect(sent.showsWithCategories == ["Face", "Brows"])
    }

    @Test("Every service sends neither list")
    func everyService() throws {
        let sent = try sentAddOn {
            $0.showsWithServiceIDs = []
            $0.showsWithCategories = nil
        }
        #expect(sent.showsWithServiceIDs == nil && sent.showsWithCategories == nil)
        let json = try #require(String(bytes: CallableJSON.encoder.encode(sent), encoding: .utf8))
        #expect(!json.contains("showsWith"))
    }

    @Test("At most 60 entries in each list, as the server takes")
    func limit() throws {
        let sent = try sentAddOn { $0.showsWithCategories = (0..<70).map { "Category \($0)" } }
        #expect(sent.showsWithCategories?.count == 60)
    }
}
