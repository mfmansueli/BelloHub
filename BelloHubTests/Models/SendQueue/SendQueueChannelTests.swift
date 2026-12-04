//
//  SendQueueChannelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The app a message opens first (D176): the one she used with this client last, else her region's.
@Suite("SendQueueChannel")
struct SendQueueChannelTests {
    @Test("The channel she used last wins; a share or nothing falls back to her region's")
    func preferred() {
        #expect(SendQueueChannel.preferred(remembered: .sms, region: .whatsapp) == .messages)
        #expect(SendQueueChannel.preferred(remembered: .whatsapp, region: .messages) == .whatsapp)
        #expect(SendQueueChannel.preferred(remembered: .share, region: .messages) == .messages)
        #expect(SendQueueChannel.preferred(remembered: nil, region: .whatsapp) == .whatsapp)
    }
}
